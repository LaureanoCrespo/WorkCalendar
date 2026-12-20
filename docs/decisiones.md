# Decisiones confirmadas (adicionales a la especificación v1)

| # | Tema | Decisión |
|---|------|----------|
| P1 | Contraseña inicial / sesión | Se obliga a cambiarla en el primer ingreso. La sesión dura 7 días. |
| P2 | Franjas de no disponibilidad | Solo las ve el administrador. El colaborador no ve las de otros. |
| P3 | Turnos en fechas pasadas | El administrador puede crearlos y editarlos. |
| P4 | Editar solicitud | El colaborador puede editar sus solicitudes mientras estén Pendientes. |
| P5 | Color personalizado | Se avisa si la distancia de color (CIEDE2000) con un color en uso es menor que 15. |
| P6 | Configuración | Solo `horas_max_semana` (por defecto 48). |
| P7 | Datos de prueba | Admin: Valeria. Colaboradores: Adriana, Karol, Andrea, Nicole, Tadeo. |
| P8 | Copiar semana anterior | Salta cruces (RN-03) y no disponibilidades aprobadas (RN-05). Una solicitud pendiente (RN-07) o superar el límite de horas (RN-13) no salta el turno: se copia y se informa en el resumen. |

## Entorno
- Desarrollo actual: PostgreSQL local en el contenedor de Claude Code, hasta conectar Neon (rama `desarrollo`).
- Prisma fijado en 7.10.1 (la etiqueta `latest` de npm apunta a una RC 8.0).
