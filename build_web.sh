#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

BASE_HREF="/v2/site/"
SITE_URL="https://costeira.app.br/v2/site"
BUILD_PATH="$ROOT_DIR/build/web"
ARCHIVE_PATH="$ROOT_DIR/build/costeira-web.zip"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

fail() {
  echo -e "${RED}$1${NC}" >&2
  exit 1
}

command -v flutter >/dev/null 2>&1 || fail "flutter nao encontrado no PATH"
command -v zip >/dev/null 2>&1 || fail "zip nao encontrado no PATH"

VERSION_LINE=$(grep -E '^version:' pubspec.yaml | head -1 | awk '{print $2}')
echo -e "${YELLOW}Costeira web build${NC}"
echo -e "Versao: ${GREEN}${VERSION_LINE}${NC}"
echo -e "Base href: ${GREEN}${BASE_HREF}${NC}"

echo -e "${YELLOW}Limpando build anterior...${NC}"
flutter clean

echo -e "${YELLOW}Atualizando dependencias...${NC}"
flutter pub get

echo -e "${YELLOW}Gerando build web release...${NC}"
flutter build web --release --base-href "$BASE_HREF"

INDEX="$BUILD_PATH/index.html"
[[ -s "$INDEX" ]] || fail "Build gerado sem index.html (ou vazio)."
grep -qF "<base href=\"$BASE_HREF\">" "$INDEX" \
  || fail "Build gerado sem <base href=\"$BASE_HREF\">. Verifique o --base-href."

# O Flutter nem sempre copia arquivos ocultos. Gera o .htaccess no pacote final.
cat > "$BUILD_PATH/.htaccess" <<EOF
DirectoryIndex index.html

<IfModule mod_rewrite.c>
  RewriteEngine On
  RewriteBase ${BASE_HREF}

  RewriteCond %{REQUEST_FILENAME} !-f
  RewriteCond %{REQUEST_FILENAME} !-d
  RewriteCond %{REQUEST_URI} !\.(js|mjs|css|json|map|png|jpg|jpeg|gif|svg|ico|webp|wasm|bin|ttf|otf|woff|woff2)\$ [NC]
  RewriteRule . ${BASE_HREF}index.html [L]
</IfModule>
EOF

# Evita publicar arquivos locais que servidores Apache costumam bloquear.
find "$BUILD_PATH" -type f -name '.env' -print -delete

CRITICAL_FILES=(
  index.html
  flutter_bootstrap.js
  main.dart.js
  manifest.json
  version.json
  assets/AssetManifest.bin.json
  assets/icon/noti.svg
  .htaccess
)
for f in "${CRITICAL_FILES[@]}"; do
  [[ -s "$BUILD_PATH/$f" ]] || fail "Build incompleto: arquivo ausente ou vazio: $f"
done

rm -f "$ARCHIVE_PATH"
(cd "$BUILD_PATH" && zip -qr "$ARCHIVE_PATH" . -x '.DS_Store' '*/.DS_Store')

for f in index.html .htaccess; do
  unzip -Z1 "$ARCHIVE_PATH" | grep -xF "$f" >/dev/null \
    || fail "Pacote ZIP invalido: $f ausente."
done

echo -e "${GREEN}Build web gerado em build/web.${NC}"
echo -e "${GREEN}Pacote para upload: build/costeira-web.zip${NC}"
echo -e "Extraia o ZIP diretamente na pasta publicada em ${SITE_URL}"
