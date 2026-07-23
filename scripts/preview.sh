#!/bin/sh

set -u

preview_host="${HCW_PREVIEW_HOST:-0.0.0.0}"
preview_port="${HCW_PREVIEW_PORT:-4242}"
preview_version=0

source_signature() {
  find \
    index.qmd _quarto.yml references.bib \
    sections images _extensions \
    -type f \
    -printf '%T@ %s %p\n' 2>/dev/null |
    sort |
    cksum
}

render_pdf() {
  if quarto render index.qmd; then
    preview_version=$((preview_version + 1))
    printf '%s\n' "$preview_version" > build/preview-version.txt
    printf '\nPDF aktualisiert. Vorschau: http://localhost:%s/\n\n' \
      "$preview_port"
  else
    printf '\nRendern fehlgeschlagen. Die letzte gültige PDF bleibt sichtbar.\n\n' >&2
  fi
}

mkdir -p build
cp scripts/preview.html build/index.html
render_pdf
previous_signature="$(source_signature)"

python3 -m http.server "$preview_port" \
  --bind "$preview_host" \
  --directory build &
server_pid=$!

cleanup() {
  kill "$server_pid" 2>/dev/null || true
}

trap cleanup EXIT
trap 'exit 0' INT TERM

while :; do
  sleep 1
  current_signature="$(source_signature)"

  if [ "$current_signature" != "$previous_signature" ]; then
    sleep 1
    current_signature="$(source_signature)"
    previous_signature="$current_signature"
    render_pdf
  fi
done
