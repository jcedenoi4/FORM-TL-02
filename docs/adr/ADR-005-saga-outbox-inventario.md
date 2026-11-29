# ADR-005 — Saga con patrón outbox para el consumo de inventario

- **Estado:** aceptado
- **Fecha:** 2026-11-27
- **PFC:** SGIRI — Sistema de Gestión de Incidencias
- **Decide:** Angello Mendoza Bermello (diseño individual), con la revisión interna del equipo
- **Requisitos afectados:** RNF-04, RNF-06

## Contexto

Cerrar una visita técnica toca tres bases: `sgiri_campo` (la visita y su informe),
`sgiri_inventario` (el descuento de repuestos) y `sgiri_incidencias` (el cierre del
ticket). Con una base por servicio (ADR-001) ya no hay una transacción que cubra
las tres, y no se quiere introducir una transacción distribuida.

Hay además un riesgo clásico: el servicio escribe en su base y luego publica el
evento. Si el proceso muere entre las dos operaciones, la base quedó cambiada y el
evento no salió nunca. Es la inconsistencia más difícil de encontrar porque no
deja rastro.

## Decisión

1. **Outbox transaccional.** Cada servicio escribe el cambio de negocio y el
   evento en una tabla `outbox` dentro de la **misma transacción local**. Un
   publicador lee la tabla y envía el mensaje; si falla, reintenta. Nunca hay
   doble escritura.
2. **Saga con compensación** para el cierre de la visita:

   | Paso | Quién | Qué hace | Si falla |
   |---|---|---|---|
   | 1 | `svc-campo` | Cierra la visita y publica `visita.finalizada` | Nada se descuenta; el ticket sigue abierto |
   | 2 | `svc-inventario` | Descuenta el stock y publica `inventario.consumido` | Publica `stock.insuficiente` |
   | 3 | `svc-incidencias` | Cierra el ticket | Queda en «revisión» y avisa al supervisor |
   | ↺ | `svc-inventario` | Si llega `ticket.reabierto`, devuelve el stock | Registra el ajuste en el kardex |

3. **Consumidores idempotentes.** Cada consumidor guarda el `eventId` procesado
   en una tabla de deduplicación; un mensaje repetido no descuenta dos veces.

## Alternativas consideradas

| Alternativa | Por qué no |
|---|---|
| Transacción distribuida (2PC) | Acopla la disponibilidad de las tres bases: si una no responde, las otras quedan bloqueadas. |
| Descuento inmediato y compensación si algo falla | Es la misma saga, pero sin outbox: si el proceso muere tras escribir, el evento se pierde y el inventario queda desfasado en silencio. |
| No descontar stock: solo registrar el consumo | El stock dejaría de ser confiable, que es justo lo que el RF-11 pide. |

## Consecuencias

**Positivas.** No hay doble escritura; el stock puede quedar unos segundos
desactualizado, pero converge; toda compensación deja rastro en el kardex y en la
auditoría.

**Negativas.** Hay una tabla `outbox` y un publicador por servicio; el equipo debe
entender que la consistencia es eventual y que el sistema tiene estados
intermedios visibles («stock pendiente de conciliar»).

**Seguimiento.** Vigilar el retraso del publicador de `outbox` y probar el camino
de compensación con un ticket reabierto antes de la PE-U2.
