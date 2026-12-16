#!/bin/sh
# Gera public/config.js a partir das variáveis de ambiente do Netlify.
# Se SUPABASE_URL / SUPABASE_ANON_KEY não estiverem definidas, ficam vazias
# e o site funciona com os dados embutidos no index.html.
set -e

OUT="public/config.js"

# Escapa \ e " para gerar uma string JavaScript válida.
esc() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

URL=$(esc "${SUPABASE_URL:-}")
KEY=$(esc "${SUPABASE_ANON_KEY:-}")

cat > "$OUT" <<JS
// Ficheiro gerado por scripts/build-config.sh durante o deploy. Não editar.
window.KNOWEVENT_CONFIG = {
  SUPABASE_URL: "$URL",
  SUPABASE_ANON_KEY: "$KEY"
};
JS

if [ -n "$URL" ]; then
  echo "build-config: public/config.js gerado com SUPABASE_URL definido."
else
  echo "build-config: SUPABASE_URL não definido; public/config.js gerado vazio."
fi
