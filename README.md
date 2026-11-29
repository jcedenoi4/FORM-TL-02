# FORM-TL-02 — Taller de diseño de arquitectura de microservicios

El equipo CMSZ reúne en este repositorio los diseños de microservicios de sus cuatro Proyectos de Fin de Carrera (PFC). El informe grupal se compila desde `docs/taller/informe_taller.tex`.

## Integrantes

| Integrante | Sección del informe | Rama | Revisa el PFC de |
| --- | --- | --- | --- |
| Cedeño Intriago Jilmar Jesus | `pfc_cedeno.tex` | `pfc/jilmar` | Angello |
| Mendoza Bermello Angello Agustin | `pfc_mendoza.tex` | `pfc/angello` | Darwin |
| Sanchez Vera Darwin Joel | `pfc_sanchez.tex` | `pfc/darwin` | Leonel |
| Zambrano Triviño Leonel Leonidas | `pfc_zambrano.tex` | `pfc/leonel` | Jilmar |

### PFC y repositorios de la entrega 1

Los datos de Jilmar, Angello y Leonel provienen de sus archivos en este repositorio; lo que aún no está registrado figura como PENDIENTE. Cada integrante completa su fila.

| Integrante | Título del PFC | Repositorio de la entrega 1 | Carpeta del diagrama |
| --- | --- | --- | --- |
| Cedeño Intriago Jilmar Jesus | Sistema de gestión de documentos de pre-sustentaciones de trabajos de titulación | <https://github.com/reyshadow0/isr701-pfc> | [`docs/diagramas/jilmar/`](docs/diagramas/jilmar/) |
| Mendoza Bermello Angello Agustin | SGIRI: Sistema de Gestión de Incidencias | <https://github.com/Amendozab5/SGIRI> | [`docs/diagramas/angello/`](docs/diagramas/angello/) |
| Sanchez Vera Darwin Joel | SGAC: Sistema de Gestión de Ayudantías de Cátedra | <https://github.com/DarwinDevCode/AD_TA-PFC-E1> | [`docs/diagramas/darwin/`](docs/diagramas/darwin/) |
| Zambrano Triviño Leonel Leonidas | Gestión de documentación para la titulación de la UTEQ | PENDIENTE | [`docs/diagramas/leonel/`](docs/diagramas/leonel/) |

Para comprobar que la entrega está completa, ejecuten `bash scripts/verificar-entrega.sh` desde la raíz del repositorio.

## Dónde va cada archivo

| Ruta | Contenido |
| --- | --- |
| `docs/taller/secciones/` | Una sección LaTeX por PFC con la tabla de servicios, el API Gateway, la comunicación entre servicios y los ajustes tras la revisión. |
| `docs/taller/referencias.bib` | Bibliografía común del informe en formato IEEE. |
| `docs/diagramas/<integrante>/` | Diagrama C4 de nivel 3 en `arquitectura.drawio` y su exportación en PDF o PNG. |
| `docs/evidencias/<integrante>/` | Bosquejo fechado y registro de la revisión cruzada. |
| `docs/adr/` | Registros de decisiones cuando la revisión cambie la arquitectura. |
| `docs/sga/` | Fuente LaTeX y PDF de una página con el enlace al repositorio. |

Usen `jilmar`, `angello`, `darwin` o `leonel` en las rutas marcadas con `<integrante>`.

## Flujo de trabajo

1. Cada integrante trabaja en su rama y registra el avance de su PFC en commits propios.
2. Al abrir el pull request hacia `main`, el revisor comprueba que el diagrama coincida con la tabla de servicios y que se justifiquen el API Gateway y los canales síncronos y asíncronos aplicables.
3. El autor incorpora la retroalimentación, conserva evidencia de la revisión y registra la decisión en un ADR si cambia la arquitectura.
4. Tras integrar las cuatro secciones, el equipo compila el informe y verifica que el enlace del PDF del SGA abra el repositorio.

## Compilar los PDF

Desde la raíz del repositorio, ejecuten estos comandos en PowerShell. El informe usa pdfLaTeX, BibTeX y los paquetes `biblatex`, `biblatex-ieee` y `csquotes`.

```powershell
Push-Location docs/taller
pdflatex -interaction=nonstopmode -halt-on-error informe_taller.tex
bibtex informe_taller
pdflatex -interaction=nonstopmode -halt-on-error informe_taller.tex
pdflatex -interaction=nonstopmode -halt-on-error informe_taller.tex
Pop-Location

Push-Location docs/sga
pdflatex -interaction=nonstopmode -halt-on-error entrega_sga.tex
Pop-Location
```

Al preparar los commits, seleccionen los archivos fuente, los PDF y las evidencias correspondientes.

## Diseño de SGIRI (Angello Mendoza)

El PFC de Angello Mendoza es **SGIRI — Sistema de Gestión de Incidencias**
(repositorio de la entrega 1: <https://github.com/Amendozab5/SGIRI>). Su sección
está en `docs/taller/secciones/pfc_mendoza.tex` y su diagrama en
`docs/diagramas/angello/arquitectura.{drawio,pdf,png}`.

El diseño tiene nueve microservicios con una base de datos propia cada uno, un API
Gateway con enrutamiento, autenticación y limitación de solicitudes, y catorce
canales marcados como síncronos o asíncronos con su tecnología y su requisito no
funcional. Las decisiones que cambian la arquitectura están en `docs/adr/`.

### El diagrama

El `.drawio` es el archivo editable: se abre en <https://app.diagrams.net> y las
cajas y las flechas se pueden mover como cualquier diagrama. El PDF y el PNG son
sus exportaciones.

El dibujo mide 1200 × 862 pt (A3 apaisado) y la sección lo inserta en el informe
como una página a escala 1:1, sin reducirlo a A4. Por eso el PDF del informe mezcla
tamaños de página: el pliego es la lámina del diagrama.

### Referencias

La sección cita cuatro artículos científicos, todos con DOI y de acceso abierto.
De cada uno queda en `docs/evidencias/angello/` la captura de la página con el
fragmento citado subrayado.
