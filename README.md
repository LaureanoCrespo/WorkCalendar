# WorkCalendar — Gestión de horarios de colaboradores

Aplicación web (Next.js + Prisma + PostgreSQL) para planificar turnos semanales (10:30–23:30, America/Lima).

Estado: **Fase 1 (base del proyecto)**. La guía completa para instalar, correr y probar se escribe en la fase 6.

## Puesta en marcha rápida
1. `cp .env.example .env` y completar `DATABASE_URL` y `AUTH_SECRET`.
2. `npm install` (genera el cliente de Prisma).
3. `npm run db:migrate` para aplicar las migraciones.
4. `npm run dev` para levantar la app y `npm test` para correr las pruebas.

Decisiones adicionales a la especificación: [docs/decisiones.md](docs/decisiones.md).
