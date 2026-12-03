#!/bin/sh
# Instala a skill de legislação tributária do Maranhão (ICMS).
#   - Com o Claude Code instalado: instala o plugin pelo marketplace (atualização automática). Caminho recomendado.
#   - Sem o Claude Code (ou com --sem-claude): copia a skill para ~/legislacao-ma-skill, para uso no VS Code
#     (Copilot), Cursor, Antigravity ou outro assistente. Depois, cole o COMECE-AQUI.md no assistente.
# Uso: sh instalar-mac-linux.sh [--sem-claude]

set -e
REPO="klaytoncampos-cmyk/legislacao-ma"
DESTINO="$HOME/legislacao-ma-skill"
KIT="$(cd "$(dirname "$0")" && pwd)"
RAIZ="$(cd "$KIT/.." && pwd)"
SKILL="$RAIZ/plugins/legislacao-tributaria-ma/skills/legislacao-tributaria-ma"

PY=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(0 if sys.version_info[0] == 3 else 1)' 2>/dev/null; then PY="$c"; break; fi
done
if [ -z "$PY" ]; then
  echo "AVISO: Python 3 não encontrado. A busca da skill precisa dele."
  echo "  Mac: instale em https://www.python.org/downloads/ (ou 'brew install python')."
  echo "  Linux: instale o pacote python3 da sua distribuição."
fi

CLAUDE="$(command -v claude || true)"
[ -z "$CLAUDE" ] && [ -x "$HOME/.local/bin/claude" ] && CLAUDE="$HOME/.local/bin/claude"

if [ -n "$CLAUDE" ] && [ "$1" != "--sem-claude" ]; then
  echo "Claude Code encontrado: instalando o plugin pelo marketplace (atualização automática)."
  "$CLAUDE" plugin marketplace add "$REPO" || true
  "$CLAUDE" plugin marketplace update legislacao-ma
  "$CLAUDE" plugin install legislacao-tributaria-ma@legislacao-ma
  echo
  echo "Pronto. Falta um passo que só você faz:"
  echo "  no Claude Code, digite /plugin, abra Marketplaces, escolha legislacao-ma e ative 'Enable auto-update'."
  echo "Depois feche e abra o Claude Code."
  exit 0
fi

if [ ! -f "$SKILL/SKILL.md" ]; then
  echo "ERRO: não achei a skill em $SKILL. Rode este script de dentro da pasta descompactada do kit."
  exit 1
fi
echo "Copiando a skill para $DESTINO ..."
mkdir -p "$DESTINO"
rm -rf "$DESTINO/legislacao-tributaria-ma.novo"
cp -R "$SKILL" "$DESTINO/legislacao-tributaria-ma.novo"
rm -rf "$DESTINO/legislacao-tributaria-ma.antigo"
[ -d "$DESTINO/legislacao-tributaria-ma" ] && mv "$DESTINO/legislacao-tributaria-ma" "$DESTINO/legislacao-tributaria-ma.antigo"
mv "$DESTINO/legislacao-tributaria-ma.novo" "$DESTINO/legislacao-tributaria-ma"
rm -rf "$DESTINO/legislacao-tributaria-ma.antigo"
cp "$KIT/atualizar-mac-linux.sh" "$KIT/COMECE-AQUI.md" "$DESTINO/"
chmod +x "$DESTINO/atualizar-mac-linux.sh"
grep -m1 '"version"' "$RAIZ/plugins/legislacao-tributaria-ma/.claude-plugin/plugin.json" | sed 's/[^0-9.]//g' > "$DESTINO/VERSAO.txt"
echo
echo "Pronto: skill em $DESTINO/legislacao-tributaria-ma (versão $(cat "$DESTINO/VERSAO.txt"))."
echo "Agora abra o seu assistente (Copilot no VS Code, Cursor, Antigravity...) e cole nele o conteúdo de"
echo "  $DESTINO/COMECE-AQUI.md"
echo "Para atualizar a base depois: sh \"$DESTINO/atualizar-mac-linux.sh\""
