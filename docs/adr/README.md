# Registros de decisión de arquitectura (ADR)

Un ADR guarda una decisión que cambia la arquitectura, con el contexto en que se
tomó y lo que se acepta perder. Se escribe cuando la decisión se toma, no al
final, y no se edita: si cambia, se escribe otro ADR que reemplaza al anterior.

## Índice

Cada integrante numera sus propios ADR porque cada uno diseña su PFC. Los de
SGIRI (Angello Mendoza) van numerados del 001 al 005; los de Jilmar Cedeño usan
el prefijo con su apellido.

| ADR | Decisión | Autor | Estado | Fecha |
|---|---|---|---|---|
| [ADR-001](ADR-001-base-de-datos-por-servicio.md) | Una base de datos por servicio | Mendoza | aceptado | 2026-11-27 |
| [ADR-002](ADR-002-grpc-interior-rest-borde.md) | gRPC en el interior, REST en el borde | Mendoza | aceptado | 2026-11-27 |
| [ADR-003](ADR-003-kafka-eventos-rabbitmq-comandos.md) | Kafka para eventos, RabbitMQ para comandos | Mendoza | aceptado | 2026-11-27 |
| [ADR-004](ADR-004-respaldo-como-capacidad-de-plataforma.md) | El respaldo deja de ser un microservicio | Mendoza | aceptado | 2026-11-27 |
| [ADR-005](ADR-005-saga-outbox-inventario.md) | Saga con outbox para el consumo de inventario | Mendoza | aceptado | 2026-11-27 |
| [ADR-TL02-CEDENO-01](ADR-TL02-CEDENO-01.md) | Almacenamiento y versiones del acta de predefensa | Cedeño | propuesto | 2026-11-28 |

## Plantilla

```markdown
# ADR-NNN — Título en una línea

- **Estado:** propuesto | aceptado | reemplazado por ADR-MMM
- **Fecha:** AAAA-MM-DD
- **PFC:** nombre del proyecto
- **Decide:** quién
- **Requisitos afectados:** RNF-xx

## Contexto
Qué situación obliga a decidir. Datos, no opiniones.

## Decisión
Qué se decidió, en una frase, y cómo se implementa.

## Alternativas consideradas
Tabla: alternativa y por qué se descartó.

## Consecuencias
Positivas, negativas y seguimiento.
```

## Convención

- Numeración consecutiva de tres dígitos; no se reutiliza un número.
- Un ADR por decisión. Si una decisión tiene dos partes independientes, son dos
  ADR.
- Las observaciones de la revisión de diseño que cambian la arquitectura se
  registran aquí y se enlazan desde la tabla de retroalimentación del documento
  LaTeX.
