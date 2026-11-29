#!/usr/bin/env bash
# Verifica que la entrega de FORM-TL-02 esté completa y que sus archivos y
# enlaces se abran. Solo usa bash y herramientas de Git Bash o Linux (grep,
# head, od y curl). Si hay Python, lo usa además para validar el XML.
#
# Uso, desde cualquier carpeta del repositorio:
#   bash scripts/verificar-entrega.sh
# Sale con código 1 si falta algo obligatorio.

set -u

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$RAIZ" || exit 2

# carpeta de diagramas y evidencias : sufijo de la sección LaTeX
INTEGRANTES=("jilmar:cedeno" "angello:mendoza" "darwin:sanchez" "leonel:zambrano")

FALTAS=0
AVISOS=0
ok()    { printf '  [OK]    %s\n' "$1"; }
falta() { printf '  [FALTA] %s\n' "$1"; FALTAS=$((FALTAS + 1)); }
aviso() { printf '  [AVISO] %s\n' "$1"; AVISOS=$((AVISOS + 1)); }

# Devuelve los primeros bytes del archivo en hexadecimal.
cabecera() { head -c "$2" "$1" 2>/dev/null | od -An -tx1 | tr -d ' \n'; }

# Comprueba que el archivo existe, no está vacío y tiene la firma de su formato.
archivo_abre() {
  local f="$1"
  [ -s "$f" ] || return 1
  case "${f,,}" in
    *.pdf)         [ "$(head -c 5 "$f")" = "%PDF-" ] ;;
    *.png)         [ "$(cabecera "$f" 8)" = "89504e470d0a1a0a" ] ;;
    *.jpg|*.jpeg)  [ "$(cabecera "$f" 3)" = "ffd8ff" ] ;;
    *)             return 0 ;;
  esac
}

PY=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import xml.dom.minidom' >/dev/null 2>&1; then
    PY="$c"; break
  fi
done

xml_valido() {
  local f="$1"
  if [ -n "$PY" ]; then
    "$PY" -I -c 'import sys, xml.dom.minidom; xml.dom.minidom.parse(sys.argv[1])' "$f" >/dev/null 2>&1
  else
    # Sin Python: comprobación mínima de la estructura de draw.io.
    grep -q '<mxfile' "$f" && grep -q '</mxfile>' "$f"
  fi
}

echo "Verificación de la entrega FORM-TL-02 ($(date '+%Y-%m-%d %H:%M'))"
echo "Repositorio: $RAIZ"
[ -n "$PY" ] && echo "Validación XML con: $PY" || echo "Validación XML: comprobación mínima (no hay Python)"

echo
echo "== Archivos comunes"
if [ -s README.md ]; then ok "README.md"; else falta "README.md"; fi
if [ -s docs/taller/informe_taller.tex ]; then ok "docs/taller/informe_taller.tex"; else falta "docs/taller/informe_taller.tex"; fi
if archivo_abre docs/taller/informe_taller.pdf; then ok "docs/taller/informe_taller.pdf (PDF válido)"
else falta "docs/taller/informe_taller.pdf (no existe o no es un PDF válido)"; fi

for par in "${INTEGRANTES[@]}"; do
  nombre="${par%%:*}"
  sufijo="${par##*:}"
  echo
  echo "== $nombre"

  # Diagrama editable y su exportación.
  shopt -s nullglob nocaseglob
  drawios=(docs/diagramas/"$nombre"/*.drawio)
  exportes=(docs/diagramas/"$nombre"/*.png docs/diagramas/"$nombre"/*.pdf)
  # Solo cuentan como bosquejo los archivos con «bosquejo» en el nombre
  # (la carpeta también guarda capturas de artículos y registros de revisión).
  fotos=(docs/evidencias/"$nombre"/*bosquejo*.jpg docs/evidencias/"$nombre"/*bosquejo*.jpeg
         docs/evidencias/"$nombre"/*bosquejo*.png
         docs/evidencias/"$nombre"-bosquejo*.jpg docs/evidencias/"$nombre"-bosquejo*.jpeg
         docs/evidencias/"$nombre"-bosquejo*.png)
  shopt -u nullglob nocaseglob

  if [ ${#drawios[@]} -eq 0 ]; then
    falta "docs/diagramas/$nombre/*.drawio"
  else
    for d in "${drawios[@]}"; do
      if xml_valido "$d"; then ok "$d (XML válido)"; else falta "$d (XML no válido)"; fi
      if grep -q 'compressed="true"' "$d"; then aviso "$d está comprimido; guárdenlo sin comprimir para que el historial muestre los cambios"; fi
    done
  fi

  if [ ${#exportes[@]} -eq 0 ]; then
    falta "docs/diagramas/$nombre/ sin exportación PNG o PDF"
  else
    for e in "${exportes[@]}"; do
      if archivo_abre "$e"; then ok "$e"; else falta "$e (vacío o dañado)"; fi
    done
  fi

  if [ ${#fotos[@]} -eq 0 ]; then
    falta "foto del bosquejo en docs/evidencias/$nombre/"
  else
    for f in "${fotos[@]}"; do
      if archivo_abre "$f"; then ok "$f"; else falta "$f (vacía o dañada)"; fi
      if ! [[ "$f" =~ [0-9]{4}-[0-9]{2}-[0-9]{2} ]]; then aviso "$f no lleva la fecha AAAA-MM-DD en el nombre"; fi
    done
  fi

  tex="docs/taller/secciones/pfc_${sufijo}.tex"
  if [ ! -s "$tex" ]; then
    falta "$tex"
  elif grep -q 'Sustituye el encabezado por el título del PFC' "$tex"; then
    falta "$tex (sigue siendo la plantilla sin completar)"
  else
    ok "$tex"
  fi
done

echo
echo "== Enlaces de README.md"
# Enlaces relativos: deben existir en el repositorio.
while IFS= read -r ruta; do
  ruta="${ruta%%#*}"
  [ -z "$ruta" ] && continue
  if [ -e "$ruta" ]; then ok "$ruta (existe)"; else falta "$ruta (enlace roto)"; fi
done < <(grep -oE '\]\([^)]+\)' README.md | sed -E 's/^\]\(//; s/\)$//' | grep -vE '^(https?:|mailto:|#)' | sort -u)

# Enlaces web: deben responder con un código menor que 400.
mapfile -t urls < <(grep -oE 'https?://[^ )>|`"]+' README.md | sort -u)
if [ ${#urls[@]} -eq 0 ]; then
  aviso "README.md no tiene enlaces web"
elif ! command -v curl >/dev/null 2>&1; then
  aviso "curl no está disponible; no se comprobaron ${#urls[@]} enlaces web"
elif ! curl -sI --max-time 8 https://github.com >/dev/null 2>&1; then
  aviso "sin conexión a la red; no se comprobaron ${#urls[@]} enlaces web"
else
  for u in "${urls[@]}"; do
    codigo="$(curl -sIL -o /dev/null -w '%{http_code}' --max-time 15 "$u")"
    if [ "$codigo" -ge 200 ] 2>/dev/null && [ "$codigo" -lt 400 ]; then ok "$u (HTTP $codigo)"
    else falta "$u (HTTP $codigo)"; fi
  done
fi
if grep -q 'PENDIENTE' README.md; then
  aviso "README.md tiene $(grep -o 'PENDIENTE' README.md | wc -l | tr -d ' ') datos PENDIENTE"
fi

echo
echo "Resumen: $FALTAS faltantes, $AVISOS avisos."
[ "$FALTAS" -eq 0 ]
