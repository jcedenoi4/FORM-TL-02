# Evidencias por integrante

Cada carpeta guarda tres cosas:

1. **El bosquejo a mano** del diagrama, con la fecha visible en la hoja.
2. **El registro de la revisión cruzada** del PFC que le tocó revisar.
3. **Los artículos citados** en el informe, completos y con el fragmento subrayado.

La ruta es `docs/evidencias/<integrante>/`, con `jilmar`, `angello`, `darwin` o
`leonel`.

## 3. Artículos citados

En `docs/evidencias/angello/` están los cuatro artículos que sostienen la sección
de SGIRI, cada uno con **una sola frase subrayada**: la que respalda una
afirmación concreta del informe. `FRAGMENTOS.md` dice cuál es esa frase y en qué
página está.

No se entregan resúmenes ni transcripciones: es el artículo completo descargado
del editor, con su DOI en la primera página. Así el docente puede verificar la
cita sin salir del repositorio.

## 1. Bosquejo a mano

El enunciado pide una fotografía del bosquejo **inicial**: el dibujo previo a la
revisión. No es la impresión del diagrama final ni una captura de draw.io.

### Qué debe verse

- El dibujo completo: servicios, sus bases de datos y las flechas con su canal.
- La **fecha escrita a mano** (día, mes y año).
- El nombre o la firma de quien dibujó.
- La hoja completa, sin recortar los bordes; legible sin ampliar.

### Nombre del archivo

```
docs/evidencias/<integrante>/bosquejo-<AAAA-MM-DD>.jpg
```

Ejemplo: `docs/evidencias/angello/bosquejo-2026-11-28.png`

Vale `.jpg` o `.png`; lo que importa es que la foto no se reencode ni se recorte.

### Cómo saber si sirve

Abrir la foto en el celular sin hacer zoom. Si se lee el nombre de cada caja y la
fecha, sirve. Si hay que ampliar, hay que repetirla.

## 2. Registro de la revisión cruzada

Cada integrante revisa el PFC de otro (ver la tabla del README). Del registro
deben quedar dos cosas:

- **La tabla de observaciones** del revisor: qué se observó, qué se cambió y, si
  no se aplicó, por qué. Va en la sección LaTeX del autor revisado, en el apartado
  de retroalimentación.
- **La evidencia** de que la revisión ocurrió: el archivo
  `revision-<revisor>-<autor>-<AAAA-MM-DD>.md` con la fecha, los participantes y
  las observaciones tal como se dijeron, o la fotografía del acta si se hizo a
  mano.

Las decisiones que cambian la arquitectura se registran además como ADR en
`docs/adr/`.

## Estado

| Integrante | Bosquejo | Revisa a | Registro |
|---|---|---|---|
| Jilmar Cedeño | pendiente | Angello | pendiente |
| Angello Mendoza | pendiente | Darwin | pendiente |
| Darwin Sánchez | pendiente | Leonel | pendiente |
| Leonel Zambrano | pendiente | Jilmar | pendiente |
