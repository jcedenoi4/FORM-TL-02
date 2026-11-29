# Revisión cruzada — Mendoza revisa el PFC de Sánchez

**Fecha:** 29 de noviembre de 2026
**Revisor:** Angello Mendoza Bermello
**Autor:** Darwin Sánchez Vera
**PFC:** SGAC, Sistema de Gestión de Ayudantías de Cátedra
**Revisado:** la sección del informe, el diagrama y los ADR-003, ADR-004 y ADR-005

## Lo que está bien

- La tabla de requisitos deja claro qué servicio manda en cada uno, y deja ver
  que el gateway no atiende ninguno. Así se comprueba que no sobra ni falta un
  servicio.
- Explican por qué no usan Kafka con el número de postulaciones. Eso se puede
  defender en la revisión.
- El apartado del bosquejo, donde dicen qué cambió entre el dibujo y el diagrama,
  es justo lo que pide el taller.

## Observaciones

| Observación | Cambio propuesto | Razón si no se aplicó |
|---|---|---|
| El contador de peticiones del gateway está en la memoria de cada instancia. Si levantan dos, cada una lleva su cuenta y el límite real se duplica, justo en el pico que el RNF-03 quiere cubrir. | Guardar la cuenta en Redis, o dejar escrito en el ADR que el gateway va en una sola instancia. | Pendiente de la respuesta del autor. |
| El RF-05 pide dos cosas, consultar el estado y recibir avisos, y tiene dos servicios marcados. Si un requisito tiene dos dueños, no se puede decir cuál cambia cuando cambia el requisito. | Partirlo en dos requisitos, uno por servicio. | Pendiente de la respuesta del autor. |
| Que no usen Kafka está bien explicado en el texto, pero no hay ADR. Si preguntan en la revisión, la respuesta está en un párrafo y no en un registro. | Un ADR-006 corto con las tres razones: volumen, no repetir el historial y no operar dos intermediarios. | Pendiente de la respuesta del autor. |
| La cuota del gateway queda para la PE-U2. Sin una cifra de partida no se puede comprobar si el diseño cumple el RNF-02. | Poner un orden de magnitud y cómo se calcula, aunque la medición fina quede para la PE-U2. | Pendiente de la respuesta del autor. |

## Veredicto

Aprobado con observaciones. El diseño cumple con lo que pide el taller y las
cuatro observaciones son de detalle; ninguna obliga a rehacer el diagrama.

Las observaciones se enviaron a Darwin el 29 de noviembre de 2026 para que las
trabaje en su tabla. Esta copia es la evidencia de la revisión.
