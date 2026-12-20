import "dotenv/config";
import { afterAll, describe, expect, it } from "vitest";
import { db } from "@/lib/db";

describe("base de datos", () => {
  afterAll(() => db.$disconnect());

  it("se conecta y tiene las cinco tablas de la v1", async () => {
    const filas = await db.$queryRaw<{ tablename: string }[]>`
      SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename <> '_prisma_migrations'`;
    expect(filas.map((f) => f.tablename).sort()).toEqual(
      ["Auditoria", "Configuracion", "SolicitudNoDisponibilidad", "Turno", "Usuario"],
    );
  });

  it("impide dos colaboradores activos con el mismo color (RN-08)", async () => {
    const base = { hash_contrasena: "x", rol: "COLABORADOR" as const, color: "#123456" };
    await expect(
      db.$transaction(async (tx) => {
        await tx.usuario.create({ data: { ...base, nombre: "A", correo: "rn08a@test.local" } });
        await tx.usuario.create({ data: { ...base, nombre: "B", correo: "rn08b@test.local" } });
      }),
    ).rejects.toThrow();
  });
});
