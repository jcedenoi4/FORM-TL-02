# ADR-003 (SGAC): API Gateway, cliente móvil y emisión del JWT

> Continúa la numeración de los ADR del SGAC (ADR-001 y ADR-002 están en
> https://github.com/DarwinDevCode/AD_TA-PFC-E1). El sufijo `darwin` evita choques
> con los ADR de otros PFC de este repositorio.

## Estado

Aceptado

## Fecha

2026-11-28

## Responsable

SANCHEZ VERA DARWIN JOEL (Arquitecto)

## Contexto

En la entrega 1, la aplicación web llama directamente a Postulaciones, Evaluación y Seguimiento (I-02 a I-04). No hay API Gateway ni cliente móvil. El taller FORM-TL-02 exige ambos: el gateway debe ser la única entrada para los clientes web y móvil y debe encargarse del enrutamiento, la autenticación y la limitación de solicitudes.

Restricciones que influyen:

- RNF-06: autenticación en el 100 % de las operaciones protegidas, con 0 accesos indebidos en la matriz de los 6 roles.
- RNF-08: TLS en las conexiones que transportan datos del SGAC.
- RNF-02 y RNF-03: pico de inscripción con 100 usuarios simultáneos y recepción disponible el 99 % del tiempo durante los 5 días.
- RNF-11: un servicio se actualiza sin redesplegar los demás.
- RNF-12: 0 dependencias obligatorias de licencia pagada.
- PFC: despliegue en la infraestructura de la UTEQ, cumplimiento de la LOPDP y equipo pequeño.
- La entrega 1 no define quién emite las credenciales ni el token.

## Opciones consideradas

### Opción A: sin gateway (como en la entrega 1)

- Ventajas: un salto de red menos y ningún contenedor adicional.
- Desventajas: cada servicio implementa por su cuenta la autenticación, el CORS y la limitación. Los clientes conocen la dirección de cada servicio (contra RNF-11). No cumple el requisito del taller.

### Opción B: Spring Cloud Gateway como gateway único para web y móvil

- Ventajas: usa el mismo stack que los servicios (ADR-004). Filtros declarativos para el enrutamiento, el JWT (Spring Security Resource Server) y la limitación (RequestRateLimiter con Bucket4j en memoria, sin Redis). Licencia Apache 2.0.
- Desventajas: es un punto único de entrada que debe vigilarse y reiniciarse si falla, y agrega un salto de red cuya latencia debe medirse frente a RNF-01.

### Opción C: gateway de terceros (Kong OSS o NGINX)

- Ventajas: productos maduros con alto rendimiento.
- Desventajas: otra tecnología y otro lenguaje de configuración que el equipo debe aprender. Algunas funciones de Kong solo existen en la edición de pago.

### Opción D: un BFF (backend for frontend) por cliente

- Ventajas: cada cliente recibe respuestas a su medida.
- Desventajas: duplica contratos y despliegues. El móvil usa un subconjunto de las mismas operaciones, así que no lo justifica.

### Cliente móvil: Ionic + Angular + Capacitor, Flutter o solo PWA

- Ionic con Capacitor (MIT) reutiliza Angular, los modelos y los servicios HTTP del cliente web. También da acceso a la cámara para las evidencias de RF-09.
- Flutter (BSD) obliga a aprender Dart y a mantener dos bases de código de interfaz.
- Una PWA sola no se instala de la misma forma en todos los dispositivos ni accede de forma uniforme a la cámara.

### Emisión del JWT: Keycloak o servicio propio

- Keycloak (Apache 2.0, OpenID Connect) administra los usuarios, las credenciales y los 6 roles desde su consola, que es la función del administrador del sistema (RNF-06). Se despliega en la infraestructura de la UTEQ, así que los datos personales no salen de la institución (LOPDP).
- Un servicio propio con Spring Authorization Server sería un microservicio sin RF que hay que programar y asegurar.
- La entrega 1 no documenta un SSO institucional, por lo que no se asume.

## Decisión tomada

Se adoptan:

1. **Opción B.** Un API Gateway con Spring Cloud Gateway, entrada única para el cliente web Angular y el cliente móvil. Cada solicitud pasa por tres filtros:
   1. Autenticación JWT: firma, emisor, expiración y rol, con las claves JWKS de Keycloak en caché.
   2. Limitación de solicitudes: cuota por usuario (`sub`) y por IP en `/auth/**`, con respuesta 429. El valor se calibra en la PE-U2 con la prueba de RNF-02.
   3. Enrutamiento por prefijo: `/auth/**` a Keycloak, y `/api/v1/convocatorias/**`, `/api/v1/postulaciones/**`, `/api/v1/evaluaciones/**`, `/api/v1/ayudantias/**` y `/api/v1/notificaciones/**` a su servicio.

   Elegibilidad no se expone. El gateway termina TLS (RNF-08) y propaga el JWT. Cada servicio vuelve a validarlo y comprueba si el usuario es dueño del recurso.
2. **Cliente móvil Ionic + Angular + Capacitor**, distribuido como APK de Android. Consume el mismo contrato REST que la web, a través del gateway. Su alcance es el del estudiante o ayudante: estado de la postulación (RF-05), planificación (RF-10), sesiones con evidencias (RF-09) y bandeja de avisos. Por el costo de la cuenta de desarrollador, iOS queda fuera del alcance.
3. **Keycloak como proveedor de identidad**, tratado como contenedor de plataforma (igual que RabbitMQ) y con su propia base `bd_identidad`. Los 6 roles de RNF-06 son roles del realm `sgac`. «Ayudante» no es un rol: es un estudiante con una ayudantía registrada en Seguimiento.

Interacciones nuevas del diagrama: I-14 (persona → móvil), I-15 y I-16 (clientes → gateway), I-17 (gateway → Keycloak, inicio de sesión), I-18 (gateway → Keycloak, JWKS) e I-19 (gateway → Notificaciones). I-02 a I-04 pasan a ser el tramo entre el gateway y el servicio.

## Consecuencias

- Positivas:
  - La autenticación, el TLS, el CORS y la limitación se aplican en un solo punto y se prueban con la matriz de RNF-06.
  - Los clientes no conocen la topología interna, así que un servicio puede moverse o actualizarse sin cambiar los clientes (RNF-11).
  - Web y móvil comparten contrato y gran parte del código Angular.
  - Las credenciales quedan en un componente probado y desplegado en la UTEQ.
- Negativas:
  - El gateway y Keycloak son dos contenedores más que desplegar, respaldar (RNF-05) y vigilar. Si el gateway cae, los clientes pierden el acceso: se necesitan una comprobación de salud y el reinicio automático del contenedor.
  - Hay un salto de red más en I-02. Su latencia se medirá en la PE-U2 para confirmar RNF-01.
  - Bucket4j en memoria solo es correcto con una instancia del gateway. Si se escala horizontalmente, la cuota debe moverse a un almacén compartido.
  - Las llamadas entre servicios (I-05, I-07) quedan protegidas por la red interna de contenedores. Usar tokens de servicio (client credentials de Keycloak) queda pendiente.

## Requisitos relacionados

RF-05, RF-09, RF-10; RNF-01, RNF-02, RNF-03, RNF-05, RNF-06, RNF-08, RNF-11, RNF-12.

## Referencias

1. ADR-001 y ADR-002 del SGAC: https://github.com/DarwinDevCode/AD_TA-PFC-E1/tree/main/docs/adr
2. Diagrama C4 nivel 3: `docs/diagramas/darwin/arquitectura.drawio`.
3. Sección del informe: `docs/taller/secciones/pfc_sanchez.tex`.
