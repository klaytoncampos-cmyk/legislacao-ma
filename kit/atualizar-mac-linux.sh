#!/bin/sh
# Atualiza a skill de legislação tributária do Maranhão instalada em ~/legislacao-ma-skill (uso fora do Claude Code).
# Baixa a versão mais nova do GitHub (arquivo público, sem login) e troca só a pasta da skill.
# Quem usa o Claude Code não precisa disto: o plugin se atualiza sozinho.

set -e
URL="https://github.com/klaytoncampos-cmyk/legislacao-ma/archive/refs/heads/main.zip"
DESTINO="$HOME/legislacao-ma-skill"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Baixando a versão mais nova..."
curl -fsSL "$URL" -o "$TMP/kit.zip"
unzip -q "$TMP/kit.zip" -d "$TMP"
RAIZ="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -1)"
SKILL="$RAIZ/plugins/legislacao-tributaria-ma/skills/legislacao-tributaria-ma"
[ -f "$SKILL/SKILL.md" ] || { echo "ERRO: o arquivo baixado não tem a skill; nada foi alterado."; exit 1; }

NOVA="$(grep -m1 '"version"' "$RAIZ/plugins/legislacao-tributaria-ma/.claude-plugin/plugin.json" | sed 's/[^0-9.]//g')"
ATUAL="$(cat "$DESTINO/VERSAO.txt" 2>/dev/null || echo nenhuma)"
if [ "$NOVA" = "$ATUAL" ]; then
  echo "Já está na versão mais nova ($ATUAL)."
  exit 0
fi
mkdir -p "$DESTINO"
rm -rf "$DESTINO/legislacao-tributaria-ma.novo"
cp -R "$SKILL" "$DESTINO/legislacao-tributaria-ma.novo"
rm -rf "$DESTINO/legislacao-tributaria-ma.antigo"
[ -d "$DESTINO/legislacao-tributaria-ma" ] && mv "$DESTINO/legislacao-tributaria-ma" "$DESTINO/legislacao-tributaria-ma.antigo"
mv "$DESTINO/legislacao-tributaria-ma.novo" "$DESTINO/legislacao-tributaria-ma"
rm -rf "$DESTINO/legislacao-tributaria-ma.antigo"
cp "$RAIZ/kit/atualizar-mac-linux.sh" "$RAIZ/kit/COMECE-AQUI.md" "$DESTINO/" 2>/dev/null || true
echo "$NOVA" > "$DESTINO/VERSAO.txt"
echo "Atualizada: $ATUAL -> $NOVA. O que mudou: $DESTINO/legislacao-tributaria-ma/ATUALIZACOES.md"
