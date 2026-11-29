# ADR-001 — Una base de datos por servicio

- **Estado:** aceptado
- **Fecha:** 2026-11-27
- **PFC:** SGIRI — Sistema de Gestión de Incidencias
- **Decide:** Angello Mendoza Bermello (diseño individual), con la revisión interna del equipo
- **Requisitos afectados:** RNF-01, RNF-03, RNF-10

## Contexto

La implementación actual de SGIRI es un solo despliegue de Spring Boot sobre una
sola base PostgreSQL. Todas las tablas viven en el esquema `soporte` — 45 tablas —
y se referencian con claves foráneas entre dominios distintos: `ticket` apunta a
`cliente`, `user`, `sucursal`, `servicio` y `sla_ticket`.

Ese esquema único produce tres problemas concretos:

1. Un reporte de SLA o de CSAT compite por las mismas conexiones que el alta de un
   ticket, y en el pico de una caída de ISP el alta se degrada (RNF-01, RNF-03).
2. Un cambio en una tabla de catálogos obliga a desplegar todo el sistema
   (RNF-10).
3. No hay forma de escalar solo la parte que recibe la carga: la base se escala
   entera o no se escala.

## Decisión

Cada microservicio administra su propia base de datos y ningún servicio lee ni
escribe en la base de otro. Son nueve bases: `sgiri_identidad`,
`sgiri_incidencias`, `sgiri_campo`, `sgiri_inventario`, `sgiri_directorio`,
`sgiri_documentos`, `sgiri_notificaciones`, `sgiri_analitica` y
`sgiri_auditoria`.

Las referencias entre servicios dejan de ser claves foráneas y pasan a ser
identificadores (`clienteId`, `ticketId`) más una copia local mínima de los datos
que el servicio necesita para responder, alimentada por eventos.

## Alternativas consideradas

| Alternativa | Por qué se descartó |
|---|---|
| Un solo esquema, como hoy | Es el problema que el taller pide resolver: acopla despliegue y escalado. |
| Una base, un esquema por servicio | Separa el espacio de nombres, pero mantiene el acoplamiento de recursos: el reporte sigue compitiendo por el mismo servidor y la misma conexión. |
| Vistas materializadas compartidas entre servicios | Crea un contrato implícito por esquema: cualquier cambio de columna rompe a los demás sin aviso. |

## Consecuencias

**Positivas.** Cada servicio se despliega y se escala solo; el reporte de SLA deja
de tocar la base transaccional; el radio de fallo de una base se limita a su
servicio.

**Negativas.** Se pierden las claves foráneas entre dominios; la integridad pasa a
ser responsabilidad de la aplicación y de las sagas (ver ADR-005); hay nueve bases
que respaldar y vigilar; las consultas que hoy son un `JOIN` pasan a ser dos
llamadas o una proyección.

**Seguimiento.** La migración no es un corte único: se aplica el patrón
*strangler*. Primero se separa el esquema y se sincroniza por eventos; después se
mueve la escritura; al final se retira la tabla del esquema original. El respaldo
se resuelve como capacidad de plataforma (ADR-004).
