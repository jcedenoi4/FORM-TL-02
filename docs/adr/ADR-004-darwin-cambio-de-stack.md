# ADR-004 (SGAC): Cambio de stack a Spring Boot, Angular y PostgreSQL por servicio

> Continúa la numeración de los ADR del SGAC. Modifica el punto 3 («Implementación
> del esqueleto») de ADR-002; el resto de ADR-002 y todo ADR-001 siguen vigentes.

## Estado

Aceptado

## Fecha

2026-11-28

## Responsable

SANCHEZ VERA DARWIN JOEL (Arquitecto)

## Contexto

ADR-002 fijó Python 3.12 con FastAPI para el esqueleto de la entrega 1. Postulaciones (servicio B) guarda sus datos en SQLite y Elegibilidad (servicio A) no tiene datos propios. El diseño de FORM-TL-02 se implementará en contenedores en la PE-U2 y se completará en la entrega 2 del PFC. Por eso el stack debe permitir:

- una base de datos independiente por servicio, sin bases compartidas (requisito del taller y ADR-001);
- varios servicios escribiendo a la vez durante el pico de inscripción (RNF-02, 100 usuarios simultáneos). SQLite es un archivo local con un solo escritor a la vez y no se ejecuta como servidor separado del servicio;
- respaldos completos cada 24 h y restauración en 4 h o menos (RNF-05);
- 0 dependencias obligatorias de licencia pagada (RNF-12) y despliegue en la infraestructura de la UTEQ;
- un gateway con autenticación JWT y limitación de solicitudes (ADR-003).

## Opciones consideradas

### Opción A: mantener Python + FastAPI y sustituir SQLite por PostgreSQL

- Ventajas: se conserva el código del esqueleto y sus pruebas.
- Desventajas: el gateway y la seguridad JWT habría que armarlos con otras piezas. El equipo del taller trabaja con Spring Boot (el PFC de SGIRI de este repositorio también lo usa), lo que facilita la revisión cruzada.

### Opción B: Spring Boot para los servicios y el gateway, Angular para la web y PostgreSQL por servicio

- Ventajas:
  - Spring Cloud Gateway, Spring Security (Resource Server), Spring Data JPA y Spring AMQP cubren el gateway, el JWT, los repositorios y RabbitMQ con un solo modelo de programación.
  - PostgreSQL ofrece concurrencia de escritura, transacciones para el patrón outbox y herramientas de respaldo (`pg_dump`).
  - Todas las licencias son libres (Apache 2.0, MIT y PostgreSQL License).
- Desventajas: hay que reescribir los servicios A y B. Los contenedores de la JVM usan más memoria que los de Python.

### Opción C: Node.js (NestJS) y PostgreSQL

- Ventajas: un solo lenguaje con Angular (TypeScript).
- Desventajas: no lo pidió el autor del PFC y el gateway requeriría otra pieza.

## Decisión tomada

Se adopta la opción B:

- Servicios y gateway: Spring Boot con Java LTS.
- Cliente web: Angular, servido por Nginx.
- Cliente móvil: Ionic + Angular + Capacitor (ADR-003).
- Datos: una instancia lógica de PostgreSQL por servicio (`bd_postulaciones`, `bd_elegibilidad`, `bd_evaluacion`, `bd_seguimiento` y `bd_notificaciones`), cada una con su usuario y sus permisos. Ningún servicio tiene credenciales de la base de otro.
- Mensajería: RabbitMQ (sin cambios respecto de ADR-002).
- Identidad: JWT emitidos por Keycloak (ADR-003).

Las versiones exactas se fijan al crear los proyectos en la PE-U2, con las LTS vigentes en ese momento.

Se conservan los contratos de la entrega 1:

- `src/contrato/elegibilidad-v1.yaml` (I-05, versión 1.0.0) y `src/contrato/sga-simulado-v1.yaml` (I-06) no cambian. La reescritura debe cumplirlos para que los casos SA-01 a SA-11 se reutilicen sin cambios.
- El SGA simulado representa un sistema externo y no forma parte del SGAC. Puede seguir en Python con FastAPI mientras respete su contrato.

## Consecuencias

- Positivas:
  - Un solo stack para el gateway, los servicios, la seguridad y la mensajería, todo sin licencias de pago (RNF-12).
  - Una base por servicio permite desplegar, escalar y respaldar cada servicio por separado (RNF-05, RNF-11).
  - El outbox de ADR-002 se implementa con transacciones de PostgreSQL.
- Negativas:
  - **Los servicios A (Elegibilidad) y B (Postulaciones) de la entrega 1 deben reescribirse en Spring Boot antes de la PE-U2.** Las pruebas en Python de `src/servicio-*/tests` dejan de aplicarse al código nuevo. Los casos de `src/pruebas/` se conservan como especificación.
  - La medición de RNF-01 y RNF-04 hecha sobre el esqueleto en Python debe repetirse sobre la implementación nueva.
  - Aumenta el consumo de memoria por contenedor, que hay que contrastar con los recursos disponibles en la infraestructura de la UTEQ.
  - El equipo necesita tiempo para Spring Cloud Gateway y Spring Security dentro de su dedicación semanal.

## Requisitos relacionados

RF-01 a RF-12 (todos se implementan sobre el nuevo stack); RNF-01, RNF-02, RNF-04, RNF-05, RNF-11, RNF-12.

## Referencias

1. ADR-002 del SGAC, punto 3: https://github.com/DarwinDevCode/AD_TA-PFC-E1/blob/main/docs/adr/ADR-002-mecanismo-de-comunicacion.md
2. Contratos de la entrega 1: https://github.com/DarwinDevCode/AD_TA-PFC-E1/tree/main/src/contrato
3. ADR-003 (SGAC): `docs/adr/ADR-003-darwin-api-gateway-y-cliente-movil.md`.
