# ADR-005 (SGAC): Base de datos propia para Elegibilidad y Notificaciones

> Continúa la numeración de los ADR del SGAC. Modifica la columna «Datos propios»
> de la tabla de contenedores de la entrega 1 (sección 08 y ADR-001, opción D),
> donde Elegibilidad y Notificaciones figuraban sin datos.

## Estado

Propuesto

## Fecha

2026-11-28

## Responsable

SANCHEZ VERA DARWIN JOEL (Arquitecto)

## Contexto

El taller exige que cada microservicio tenga su propia base de datos y que no haya bases compartidas. En la entrega 1, Postulaciones, Evaluación y Seguimiento tienen base, pero Elegibilidad y Notificaciones figuran con «Ninguno».

- **Elegibilidad.** Es el único punto de contacto con el SGA y solo lee (RNF-10). RF-03 pide registrar cada requisito como «Cumple», «No cumple» o «Dato faltante» con la fecha de consulta. RNF-07 pide registrar los cambios con usuario y fecha y conservarlos 2 años. En la entrega 1 solo Postulaciones guarda el resultado, y no queda constancia de qué consultas se hicieron al SGA.
- **Notificaciones.** ADR-002 exige que los avisos no se pierdan. RabbitMQ entrega al menos una vez, así que un evento puede llegar repetido. Sin datos propios, Notificaciones no puede saber qué eventos ya procesó, ni reintentar un correo fallido, ni mostrar al usuario su bandeja de avisos (RF-05).
- **LOPDP.** Las consultas al SGA tratan datos académicos personales. Cualquier copia debe limitarse a lo necesario.

## Opciones consideradas

### Opción A: mantener ambos servicios sin datos y justificarlo

- Ventajas: menos contenedores de base de datos.
- Desventajas: incumple el requisito del taller. Elegibilidad no deja evidencia de sus lecturas al SGA (RNF-07, RNF-10). Notificaciones no puede descartar duplicados ni reintentar.

### Opción B: Elegibilidad guarda una copia del expediente académico como caché

- Ventajas: podría responder aunque el SGA no esté disponible.
- Desventajas: validaría con datos que pueden estar desactualizados, cuando la entrega 1 prioriza la consistencia del resultado académico. Además conserva más datos personales de los necesarios (LOPDP) y contradice RNF-04, que exige «Validación pendiente» cuando el SGA no responde.

### Opción C: Elegibilidad guarda solo el registro de consultas; Notificaciones guarda avisos y eventos procesados

- Ventajas: cumple el requisito del taller y deja evidencia de RF-03, RNF-07 y RNF-10. Hace idempotente el consumo de eventos y permite reintentos y bandeja. Elegibilidad no conserva el expediente.
- Desventajas: hay dos bases más que respaldar (RNF-05) y una política de retención que aplicar.

## Decisión tomada

Se adopta la opción C.

- **`bd_elegibilidad`** (PostgreSQL, solo de Elegibilidad) guarda por cada consulta: estudiante, asignatura, fecha y hora en UTC, código de respuesta (200, 404 o 503) y resultado por requisito con el valor evaluado.
  - No se usa como caché: cada validación vuelve a consultar el SGA.
  - Se conserva 2 años desde el cierre de la convocatoria (RNF-07) y luego se elimina.
  - El contrato de I-05 (1.0.0) no cambia.
  - Postulaciones sigue siendo dueña del estado de validación de la postulación y del reintento cada 60 s (ADR-002).
- **`bd_notificaciones`** (PostgreSQL, solo de Notificaciones) guarda los avisos con su destinatario, tipo, estado de entrega e intentos, y los identificadores de los eventos ya procesados. Así descarta los duplicados. También respalda `GET /api/v1/notificaciones` (I-19).

## Consecuencias

- Positivas:
  - Los cinco servicios cumplen «una base por servicio» sin bases compartidas.
  - Las lecturas al SGA quedan auditadas, lo que facilita verificar RNF-10.
  - Los avisos repetidos no llegan dos veces al usuario y los fallidos se reintentan.
- Negativas:
  - Hay dos bases más que crear, respaldar y restaurar dentro de los tiempos de RNF-05.
  - Hay que programar la eliminación del registro de consultas cuando venza el plazo de retención.
  - Si la revisión de diseño considera innecesaria alguna de las dos bases, este ADR se reemplaza por otro.

## Requisitos relacionados

RF-03, RF-05; RNF-04, RNF-05, RNF-07, RNF-10, RNF-11.

## Referencias

1. Tabla de contenedores de la entrega 1: https://github.com/DarwinDevCode/AD_TA-PFC-E1/blob/main/docs/secciones/08-arquitectura-c4.tex
2. ADR-001 y ADR-002 del SGAC: https://github.com/DarwinDevCode/AD_TA-PFC-E1/tree/main/docs/adr
3. Contrato de I-05: https://github.com/DarwinDevCode/AD_TA-PFC-E1/blob/main/src/contrato/elegibilidad-v1.yaml
