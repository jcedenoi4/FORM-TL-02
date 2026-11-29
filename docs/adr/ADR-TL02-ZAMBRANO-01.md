# ADR-TL02-ZAMBRANO-01 — Separación del backend y propiedad de los datos

**Estado** · Propuesto para FORM-TL-02  
**Fecha** · 28 de noviembre de 2026  
**PFC** · Gestión de documentación para la titulación de la UTEQ

## Contexto

El documento original del proyecto describe una arquitectura cliente-servidor con Angular, Spring Boot y PostgreSQL. El backend concentra la lógica de autenticación, documentación y procesos académicos. Para FORM-TL-02 se propone separar las responsabilidades de negocio para permitir el despliegue independiente y reducir el impacto de los fallos. Los requisitos RNF-01, RNF-02, RNF-04 y RNF-06 establecen objetivos de rendimiento, disponibilidad, seguridad y recuperación de datos.

## Decisión propuesta

Se divide el backend en siete microservicios: Identidad, Anteproyectos, Asignaciones, Tutorías, Evaluaciones, Legalización y Notificaciones. Cada uno administra su propia base PostgreSQL, con credenciales independientes. Ningún servicio accede directamente a la base de otro.

El API Gateway centraliza el acceso de los clientes web y móvil, valida JWT, enruta solicitudes REST y limita las peticiones. Los servicios verifican los permisos de sus operaciones. Las consultas internas que requieren respuesta inmediata utilizan gRPC. Por ejemplo, Evaluaciones consulta a Tutorías antes de registrar una calificación, según RB-02. Si la consulta obligatoria falla, la operación no se confirma.

Los avisos se procesan de forma asíncrona con RabbitMQ. Los servicios productores guardan el cambio de negocio y su evento pendiente en una misma transacción local mediante Outbox. Notificaciones consume los eventos y registra el estado del envío. Se prevén reintentos e identificadores de evento para reducir duplicados; la entrega es al menos una vez. Anteproyectos y Legalización conservan sus archivos en espacios privados separados de Azure Blob Storage.

## Alternativas consideradas

| Opción | Consecuencia |
| --- | --- |
| Mantener un backend centralizado | Simplifica el desarrollo y las transacciones, pero limita el despliegue independiente. |
| Microservicios con una base de datos compartida | Facilita las consultas, pero aumenta el acoplamiento y contradice el enunciado del taller. |
| Microservicios con bases de datos independientes | Permite separar responsabilidades y accesos, pero requiere contratos de comunicación y mecanismos de consistencia. |

## Verificación prevista para E2

| Caso | Resultado esperado |
| --- | --- |
| Notificaciones o RabbitMQ no está disponible | Las operaciones de negocio pueden finalizar y los eventos permanecen pendientes en Outbox hasta la recuperación (RNF-02, RF-10). |
| Tutorías no confirma actas previas | Evaluaciones no registra la calificación (RB-02). |
| Un servicio intenta acceder a la base de otro | El acceso se rechaza por falta de permisos (RNF-04). |
| Se produce un fallo en la persistencia | Se comprueba la recuperación de archivos y registros mediante respaldos diarios (RNF-06). |
| Se realizan pruebas de rendimiento | Se verifica si al menos el 95 % de las solicitudes responde en menos de tres segundos (RNF-01). |

## Referencias

- Documento original «Gestión de documentación para la titulación», secciones 13 y 27.1.
- [Diagrama C4 nivel 3](../diagramas/leonel/c4-nivel3-leonel.drawio).
- [Sección del taller](../taller/secciones/pfc_zambrano.tex).

Esta decisión se registra como propuesta de diseño del taller. Su relación con los ADR de la entrega 1 y cualquier modificación derivada de la revisión docente quedan pendientes de confirmación.
