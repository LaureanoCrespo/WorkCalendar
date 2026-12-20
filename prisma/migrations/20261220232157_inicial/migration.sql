-- CreateEnum
CREATE TYPE "Rol" AS ENUM ('ADMIN', 'COLABORADOR');

-- CreateEnum
CREATE TYPE "TipoSolicitud" AS ENUM ('PUNTUAL', 'RECURRENTE');

-- CreateEnum
CREATE TYPE "EstadoSolicitud" AS ENUM ('PENDIENTE', 'APROBADA', 'RECHAZADA', 'CANCELADA');

-- CreateTable
CREATE TABLE "Usuario" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,
    "correo" TEXT NOT NULL,
    "hash_contrasena" TEXT NOT NULL,
    "rol" "Rol" NOT NULL,
    "color" VARCHAR(7),
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "debe_cambiar_contrasena" BOOLEAN NOT NULL DEFAULT true,
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Usuario_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Turno" (
    "id" SERIAL NOT NULL,
    "colaborador_id" INTEGER NOT NULL,
    "fecha" DATE NOT NULL,
    "hora_inicio" VARCHAR(5) NOT NULL,
    "hora_fin" VARCHAR(5) NOT NULL,
    "creado_por" INTEGER NOT NULL,
    "forzado" BOOLEAN NOT NULL DEFAULT false,
    "solicitud_ignorada_id" INTEGER,
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Turno_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SolicitudNoDisponibilidad" (
    "id" SERIAL NOT NULL,
    "colaborador_id" INTEGER NOT NULL,
    "tipo" "TipoSolicitud" NOT NULL,
    "fecha" DATE,
    "dia_semana" SMALLINT,
    "fecha_desde" DATE,
    "fecha_hasta" DATE,
    "hora_inicio" VARCHAR(5) NOT NULL,
    "hora_fin" VARCHAR(5) NOT NULL,
    "motivo" TEXT,
    "estado" "EstadoSolicitud" NOT NULL DEFAULT 'PENDIENTE',
    "motivo_rechazo" TEXT,
    "revisado_por" INTEGER,
    "revisado_en" TIMESTAMP(3),
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "SolicitudNoDisponibilidad_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Auditoria" (
    "id" SERIAL NOT NULL,
    "usuario_id" INTEGER NOT NULL,
    "accion" TEXT NOT NULL,
    "entidad" TEXT NOT NULL,
    "entidad_id" INTEGER,
    "detalle" JSONB,
    "fecha_hora" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Auditoria_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Configuracion" (
    "clave" TEXT NOT NULL,
    "valor" TEXT NOT NULL,

    CONSTRAINT "Configuracion_pkey" PRIMARY KEY ("clave")
);

-- CreateIndex
CREATE UNIQUE INDEX "Usuario_correo_key" ON "Usuario"("correo");

-- CreateIndex
CREATE INDEX "Turno_fecha_idx" ON "Turno"("fecha");

-- CreateIndex
CREATE INDEX "Turno_colaborador_id_fecha_idx" ON "Turno"("colaborador_id", "fecha");

-- CreateIndex
CREATE INDEX "SolicitudNoDisponibilidad_colaborador_id_estado_idx" ON "SolicitudNoDisponibilidad"("colaborador_id", "estado");

-- CreateIndex
CREATE INDEX "SolicitudNoDisponibilidad_estado_idx" ON "SolicitudNoDisponibilidad"("estado");

-- CreateIndex
CREATE INDEX "Auditoria_entidad_entidad_id_idx" ON "Auditoria"("entidad", "entidad_id");

-- CreateIndex
CREATE INDEX "Auditoria_fecha_hora_idx" ON "Auditoria"("fecha_hora");

-- AddForeignKey
ALTER TABLE "Turno" ADD CONSTRAINT "Turno_colaborador_id_fkey" FOREIGN KEY ("colaborador_id") REFERENCES "Usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Turno" ADD CONSTRAINT "Turno_creado_por_fkey" FOREIGN KEY ("creado_por") REFERENCES "Usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Turno" ADD CONSTRAINT "Turno_solicitud_ignorada_id_fkey" FOREIGN KEY ("solicitud_ignorada_id") REFERENCES "SolicitudNoDisponibilidad"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SolicitudNoDisponibilidad" ADD CONSTRAINT "SolicitudNoDisponibilidad_colaborador_id_fkey" FOREIGN KEY ("colaborador_id") REFERENCES "Usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SolicitudNoDisponibilidad" ADD CONSTRAINT "SolicitudNoDisponibilidad_revisado_por_fkey" FOREIGN KEY ("revisado_por") REFERENCES "Usuario"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Auditoria" ADD CONSTRAINT "Auditoria_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "Usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Restricciones adicionales (respaldo en BD de las reglas de dominio)

-- RN-08: dos colaboradores activos no comparten color.
CREATE UNIQUE INDEX "Usuario_color_activo_unico" ON "Usuario" (lower("color"))
  WHERE "activo" = true AND "rol" = 'COLABORADOR' AND "color" IS NOT NULL;

-- Administradores sin color; colaboradores con color hex.
ALTER TABLE "Usuario" ADD CONSTRAINT "Usuario_color_por_rol" CHECK (
  ("rol" = 'ADMIN' AND "color" IS NULL) OR
  ("rol" = 'COLABORADOR' AND "color" ~ '^#[0-9A-Fa-f]{6}$')
);

-- RN-01: horas en bloques de 30 min entre 10:30 y 23:30, fin posterior al inicio.
ALTER TABLE "Turno" ADD CONSTRAINT "Turno_horas_validas" CHECK (
  "hora_inicio" ~ '^([01][0-9]|2[0-3]):(00|30)$' AND "hora_fin" ~ '^([01][0-9]|2[0-3]):(00|30)$'
  AND "hora_inicio" >= '10:30' AND "hora_fin" <= '23:30' AND "hora_fin" > "hora_inicio"
);
ALTER TABLE "SolicitudNoDisponibilidad" ADD CONSTRAINT "Solicitud_horas_validas" CHECK (
  "hora_inicio" ~ '^([01][0-9]|2[0-3]):(00|30)$' AND "hora_fin" ~ '^([01][0-9]|2[0-3]):(00|30)$'
  AND "hora_inicio" >= '10:30' AND "hora_fin" <= '23:30' AND "hora_fin" > "hora_inicio"
);

-- Coherencia de campos según el tipo de solicitud.
ALTER TABLE "SolicitudNoDisponibilidad" ADD CONSTRAINT "Solicitud_campos_por_tipo" CHECK (
  ("tipo" = 'PUNTUAL' AND "fecha" IS NOT NULL AND "dia_semana" IS NULL AND "fecha_desde" IS NULL AND "fecha_hasta" IS NULL) OR
  ("tipo" = 'RECURRENTE' AND "fecha" IS NULL AND "dia_semana" BETWEEN 1 AND 7
     AND "fecha_desde" IS NOT NULL AND "fecha_hasta" IS NOT NULL AND "fecha_hasta" >= "fecha_desde")
);

-- RN-09: rechazar exige motivo.
ALTER TABLE "SolicitudNoDisponibilidad" ADD CONSTRAINT "Solicitud_rechazo_con_motivo" CHECK (
  "estado" <> 'RECHAZADA' OR ("motivo_rechazo" IS NOT NULL AND length(trim("motivo_rechazo")) > 0)
);
