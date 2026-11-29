# ADR-002 — gRPC para las llamadas internas síncronas y REST en el borde

- **Estado:** aceptado
- **Fecha:** 2026-11-27
- **PFC:** SGIRI — Sistema de Gestión de Incidencias
- **Decide:** Angello Mendoza Bermello (diseño individual), con la revisión interna del equipo
- **Requisitos afectados:** RNF-01, RNF-05, RNF-07

## Contexto

El diseño tiene dos clases de llamada síncrona. En el borde, los clientes web y
móvil consumen la API. Dentro del backend, tres llamadas de validación ocurren en
el camino crítico de una petición: el gateway consulta el estado de un token
(C2), incidencias confirma que el cliente y la sucursal existen (C4) y campo pide
el estado vigente del ticket antes de registrar la visita (C5).

La medición de la PE-U1, hecha por el equipo con tres nodos en procesos separados
y cinco corridas por tanda, dejó estos valores: con 100 B en modo secuencial, la
mediana del RTT fue 0,6171 ms en gRPC y 0,0953 ms en TCP; con 100 B en modo
concurrente, gRPC sostuvo 2 112,9 mensajes por segundo. Es decir, gRPC tiene un
costo fijo por llamada frente a TCP, pero ese costo es de décimas de milisegundo.

## Decisión

- **Borde (C1, C3, C12, C14):** REST/JSON sobre HTTPS.
- **Interior síncrono (C2, C4, C5):** gRPC con contratos en Protocol Buffers.

El criterio no es la velocidad cruda: es el contrato. Una llamada interna que
viaja con un `.proto` falla al compilar si el campo cambia de tipo, y el plazo
(*deadline*) viaja con la llamada, de modo que un servicio lento no deja colgada a
la cadena entera.

## Alternativas consideradas

| Alternativa | Por qué no |
|---|---|
| REST/JSON en todas partes | Es más simple de operar, pero obliga a validar el cuerpo a mano en cada llamada interna y no propaga plazos. |
| gRPC también en el borde | El navegador no habla gRPC nativo: exigiría *grpc-web* y un proxy adicional en el gateway. |
| GraphQL en el borde | Resolvería el exceso de campos en el móvil, pero añade un servidor de esquema que versionar y proteger; las pantallas del PFC consumen respuestas fijas. |
| Solo mensajería, sin llamadas síncronas | No sirve para una validación: el usuario espera la respuesta antes de continuar. |

## Consecuencias

**Positivas.** Contratos explícitos y versionados; menos código de validación;
2 113 mensajes por segundo medidos, muy por encima de la carga esperada.

**Negativas.** Hay que mantener archivos `.proto` y regenerar los clientes en cada
cambio; el equipo necesita una herramienta más en la cadena; gRPC fue 547 % más
lento que TCP con 100 B y esa diferencia hay que explicarla, no esconderla.

**Seguimiento.** Versionar los `.proto` con la regla de compatibilidad hacia atrás
(no reutilizar números de campo) y publicar el contrato junto con el servicio.
