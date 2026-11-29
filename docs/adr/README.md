# Registros de decisión de arquitectura (ADR)

Un ADR guarda una decisión que cambia la arquitectura, con el contexto en que se
tomó y lo que se acepta perder. Se escribe cuando la decisión se toma, no al
final, y no se edita: si cambia, se escribe otro ADR que reemplaza al anterior.

## Índice

Cada integrante numera sus ADR dentro de su propio PFC, porque cada uno diseña un
sistema distinto. Por eso hay tres ADR con el número 003, 004 y 005: son de
proyectos diferentes y el apellido en el archivo indica a cuál pertenecen.

| ADR | Decisión | PFC | Autor | Estado | Fecha |
|---|---|---|---|---|---|
| [ADR-001](ADR-001-base-de-datos-por-servicio.md) | Una base de datos por servicio | SGIRI | Mendoza | aceptado | 2026-11-27 |
| [ADR-002](ADR-002-grpc-interior-rest-borde.md) | gRPC en el interior, REST en el borde | SGIRI | Mendoza | aceptado | 2026-11-27 |
| [ADR-003](ADR-003-kafka-eventos-rabbitmq-comandos.md) | Kafka para eventos, RabbitMQ para comandos | SGIRI | Mendoza | aceptado | 2026-11-27 |
| [ADR-004](ADR-004-respaldo-como-capacidad-de-plataforma.md) | El respaldo deja de ser un microservicio | SGIRI | Mendoza | aceptado | 2026-11-27 |
| [ADR-005](ADR-005-saga-outbox-inventario.md) | Saga con outbox para el consumo de inventario | SGIRI | Mendoza | aceptado | 2026-11-27 |
| [ADR-TL02-CEDENO-01](ADR-TL02-CEDENO-01.md) | Almacenamiento y versiones del acta de predefensa | Pre-sustentaciones | Cedeño | propuesto | 2026-11-28 |
| [ADR-003-darwin-api-gateway-y-cliente-movil](ADR-003-darwin-api-gateway-y-cliente-movil.md) | API Gateway, cliente móvil y emisión del JWT | SGAC | Sánchez | propuesto | 2026-11-28 |
| [ADR-004-darwin-cambio-de-stack](ADR-004-darwin-cambio-de-stack.md) | Cambio de stack a Spring Boot, Angular y PostgreSQL por servicio | SGAC | Sánchez | propuesto | 2026-11-28 |
| [ADR-005-darwin-base-propia-elegibilidad-y-notificaciones](ADR-005-darwin-base-propia-elegibilidad-y-notificaciones.md) | Base propia para Elegibilidad y Notificaciones | SGAC | Sánchez | propuesto | 2026-11-28 |
| [ADR-TL02-ZAMBRANO-01](ADR-TL02-ZAMBRANO-01.md) | Separación del backend y propiedad de los datos | Titulación | Zambrano | propuesto | 2026-11-28 |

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

- Cada integrante numera sus ADR dentro de su PFC; el nombre del archivo lleva el
  apellido cuando el número se repite entre proyectos.
- Un ADR por decisión. Si una decisión tiene dos partes independientes, son dos
  ADR.
- Las observaciones de la revisión de diseño que cambian la arquitectura se
  registran aquí y se enlazan desde la tabla de retroalimentación del documento
  LaTeX.
