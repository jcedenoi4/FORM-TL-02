# FORM-TL-02 — Taller de diseño de arquitectura de microservicios

El equipo CMSZ reúne en este repositorio los diseños de microservicios de sus cuatro Proyectos de Fin de Carrera (PFC). El informe grupal se compila desde `docs/taller/informe_taller.tex`.

## Integrantes

| Integrante | Sección del informe | Rama | Revisa el PFC de |
| --- | --- | --- | --- |
| Cedeño Intriago Jilmar Jesus | `pfc_cedeno.tex` | `pfc/jilmar` | Angello |
| Mendoza Bermello Angello Agustin | `pfc_mendoza.tex` | `pfc/angello` | Darwin |
| Sanchez Vera Darwin Joel | `pfc_sanchez.tex` | `pfc/darwin` | Leonel |
| Zambrano Triviño Leonel Leonidas | `pfc_zambrano.tex` | `pfc/leonel` | Jilmar |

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
