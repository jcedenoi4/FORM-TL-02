# ADR-004 — El respaldo deja de ser un microservicio

- **Estado:** aceptado
- **Fecha:** 2026-11-27
- **PFC:** SGIRI — Sistema de Gestión de Incidencias
- **Decide:** Angello Mendoza Bermello (diseño individual), con la revisión interna del equipo
- **Requisitos afectados:** RNF-08

## Contexto

El monolito actual expone `/api/admin/backup` con seis operaciones: generar,
restaurar, configurar, historial, ejecución periódica y borrado de archivos
locales. Tiene además un planificador (`BackupScheduler`) y una tabla
`registro_backup`.

En el diseño de nueve bases ese controlador no puede cumplir su promesa. Un
respaldo lógico disparado desde una aplicación que solo ve *su* base no puede
garantizar un punto de restauración coherente entre nueve bases: si el respaldo
tarda ocho minutos, las otras ocho bases siguen cambiando.

## Decisión

El respaldo se retira del diseño de microservicios y pasa a ser una capacidad de
plataforma:

- Respaldo físico y archivo de WAL por base, con la herramienta del motor
  (`pg_basebackup` + retención), no con código de la aplicación.
- Copia de los objetos del almacén (documentos y firmas) con la política de
  versiones del propio almacén.
- Respaldo de los manifiestos y volúmenes del clúster con la herramienta de
  plataforma (Velero o equivalente).
- La tabla `registro_backup` desaparece; el historial de respaldos lo reporta la
  plataforma.

## Alternativas consideradas

| Alternativa | Por qué no |
|---|---|
| Mantener el controlador dentro de un servicio | Un servicio no debe conocer ni tocar las bases de los demás; sería una base compartida por la puerta de atrás. |
| Crear un `svc-respaldo` | Automatiza lo mismo que ya hace la plataforma, con más código que mantener y un punto único de fallo nuevo. |
| Respaldo solo lógico por servicio, coordinado por hora | No da un punto de restauración común; restaurar deja las bases desfasadas entre sí. |

## Consecuencias

**Positivas.** El respaldo se hace con herramientas probadas, fuera del camino de
la aplicación, y no compite con las peticiones de los usuarios. Desaparece un
controlador administrativo que era, además, un riesgo de seguridad: permitía
restaurar con una llamada HTTP.

**Negativas.** El equipo pierde la comodidad de un botón en el panel. Restaurar
exige procedimiento documentado y alguien con acceso a la plataforma.

**Seguimiento.** Escribir el procedimiento de restauración y probarlo una vez
antes de la entrega 2; un respaldo que nunca se restauró no es un respaldo.
