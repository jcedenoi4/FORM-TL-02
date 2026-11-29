# ADR-003 — Kafka para eventos de dominio y RabbitMQ para comandos

- **Estado:** aceptado
- **Fecha:** 2026-11-27
- **PFC:** SGIRI — Sistema de Gestión de Incidencias
- **Decide:** Angello Mendoza Bermello (diseño individual), con la revisión interna del equipo
- **Requisitos afectados:** RNF-02, RNF-04, RNF-06

## Contexto

Hay dos formas de mensaje en el diseño y no se comportan igual:

- Un **hecho** que ya ocurrió (`ticket.cerrado`, `visita.finalizada`) lo necesitan
  varios consumidores independientes —auditoría, analítica— y debe poder releerse
  para reconstruir una proyección. Si la analítica se cae una hora, al volver tiene
  que ponerse al día sin pedirle nada a nadie.
- Una **tarea** tiene un destinatario (`enviar correo`, `crear visita`), se
  confirma individualmente, se reintenta con retroceso y, si nadie la puede
  procesar, termina en una cola de mensajes muertos.

Forzar las dos formas en un solo intermediario obliga a implementar a mano lo que
el otro ya trae.

## Decisión

- **Kafka** para eventos de dominio: C8 (auditoría), C9 (analítica) y C10
  (consumo de inventario). Particionado por `ticketId` para conservar el orden por
  agregado; retención de siete días.
- **RabbitMQ** para comandos y tareas: C6 (crear visita), C7 (notificar) y C11
  (consumir repuestos). Una cola por consumidor, confirmación individual,
  reintentos con retroceso y cola de mensajes muertos.

## Alternativas consideradas

| Alternativa | Por qué no |
|---|---|
| Solo Kafka | La notificación de un correo fallido exigiría construir a mano reintentos y cola de muertos; cada consumidor nuevo obliga a un grupo más. |
| Solo RabbitMQ | Una cola entrega y olvida: no se puede releer para reconstruir un indicador; habría que pedirle los datos a nueve servicios. |
| Mensajería sobre la base (tabla de eventos) | Convierte la base en el punto único de fallo que el diseño intenta evitar. |

## Consecuencias

**Positivas.** Kafka da relectura y orden por agregado; RabbitMQ da reintentos y
cola de muertos sin código propio. Cada mensaje va al intermediario cuya forma le
corresponde.

**Negativas.** Son dos sistemas que operar, vigilar y respaldar; el equipo debe
saber cuál usar y la regla tiene que quedar escrita, o se vuelve un criterio
personal.

**Seguimiento.** Documentar la regla en la guía del equipo: «¿lo van a leer varios
y hay que poder releerlo? Kafka. ¿Es una tarea con un dueño y hay que
reintentarla? RabbitMQ».
