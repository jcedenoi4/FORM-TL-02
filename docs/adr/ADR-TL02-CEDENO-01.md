# ADR-TL02-CEDENO-01 — Almacenamiento y versiones del acta de predefensa

**Estado** · Propuesto para FORM-TL-02  
**Fecha** · 28 de noviembre de 2026  
**PFC** · Sistema de gestión de documentos de pre-sustentaciones de trabajos de titulación

## Contexto

El ADR-001 del PFC asigna las notas y actas a Evaluación y actas, y destina MinIO al almacenamiento de PDF. El diagrama de contenedores de E1 muestra el acceso a MinIO de Solicitudes y documentos. Para E2 hace falta explicitar cómo Evaluación almacena y recupera su PDF de acta. El RNF-04 pide conservar las notas y las actas de forma permanente. HU-09 y el riesgo R02 requieren usar las tres evaluaciones vigentes del tribunal.

## Decisión propuesta

Evaluación y actas conserva en su PostgreSQL primario el identificador de solicitud, las versiones de las notas usadas, el estado del acta y la clave del objeto. Guarda cada PDF de acta en un bucket de MinIO dedicado, usando una cuenta con permisos limitados a ese bucket. Las descargas pasan por Evaluación tras comprobar el permiso sobre el expediente.

Al generar el acta, el servicio obtiene una versión confirmada de cada evaluación del tribunal en la base primaria. Guarda el PDF con una clave de versión e incorpora la referencia en PostgreSQL tras volver a comprobar esas versiones. Solo habilita la descarga cuando se ha guardado el objeto y su referencia está confirmada. Si alguna nota cambió durante la generación, reintenta con una nueva lectura. Si falla el registro después de guardar el objeto, la versión queda sin publicar y puede reconciliarse sin afectar actas confirmadas.

El registro de firma se realiza después de generar el acta. `ActaFirmada` se publica por RabbitMQ tras confirmar ese estado y permite que Notificaciones entregue el aviso de forma diferida.

## Alternativas consideradas

| Opción | Consecuencia |
| --- | --- |
| Guardar el PDF como binario en PostgreSQL | Simplifica la consistencia del registro y el archivo, pero aumenta el tamaño de la base y sus copias. |
| Usar el almacenamiento de Solicitudes | Difiere la gestión del archivo a otro servicio y añade una dependencia al generar o descargar el acta. |
| Usar un bucket exclusivo de Evaluación en MinIO | Conserva la propiedad del acta y permite separar los permisos y la retención de los informes. Requiere verificar la escritura en el almacén y el registro de metadatos. |

## Verificación prevista para E2

| Caso | Resultado esperado |
| --- | --- |
| Falta una evaluación o PostgreSQL primario está indisponible | El servicio bloquea la generación del acta (HU-09, R02). |
| Una calificación cambia mientras se genera el archivo | Se detecta el cambio de versión antes de publicar el PDF y el nuevo intento toma las notas vigentes. |
| MinIO falla o PostgreSQL falla después de guardar el objeto | La nueva acta queda sin publicar. Las versiones ya confirmadas conservan su registro. |
| Se ejecuta la limpieza documental | Se eliminan cero actas confirmadas y cero notas (RNF-04). |
| Un usuario de otro expediente solicita el PDF | La descarga se rechaza (RNF-06). |

Fuentes del PFC: [ADR-001](https://github.com/reyshadow0/isr701-pfc/blob/main/docs/adr/ADR-001-estilo-arquitectura.md) y [requisitos](https://github.com/reyshadow0/isr701-pfc/blob/main/docs/secciones/05-requisitos.tex).
