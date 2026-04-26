#!/bin/bash
# Instala o LaunchAgent que conecta o iPad via Sidecar no login.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONNECT_SCRIPT="$SCRIPT_DIR/connect-ipad.sh"
PLIST_SRC="$SCRIPT_DIR/com.user.ipad-sidecar.plist"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
PLIST_DEST="$LAUNCH_AGENTS_DIR/com.user.ipad-sidecar.plist"
LOG_FILE="$HOME/.ipad-connect.log"

echo "=== Instalador: Conexão automática iPad Sidecar ==="

# Verifica macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo "ERRO: Este instalador requer macOS."
    exit 1
fi

# Torna o script executável
chmod +x "$CONNECT_SCRIPT"

# Cria o diretório de LaunchAgents se necessário
mkdir -p "$LAUNCH_AGENTS_DIR"

# Substitui os placeholders no plist e instala
sed \
    -e "s|SCRIPT_PATH_PLACEHOLDER|$CONNECT_SCRIPT|g" \
    -e "s|LOG_PATH_PLACEHOLDER|$LOG_FILE|g" \
    "$PLIST_SRC" > "$PLIST_DEST"

echo "✓ Plist instalado em: $PLIST_DEST"

# Opcional: configura o nome do iPad
if [[ -z "${IPAD_NAME:-}" ]]; then
    echo ""
    echo "Qual é o nome do seu iPad? (deixe em branco para tentar qualquer iPad)"
    read -r IPAD_NAME_INPUT
    if [[ -n "$IPAD_NAME_INPUT" ]]; then
        # Insere o nome no plist já instalado
        /usr/libexec/PlistBuddy -c \
            "Set :EnvironmentVariables:IPAD_NAME $IPAD_NAME_INPUT" \
            "$PLIST_DEST"
        echo "✓ Nome do iPad configurado: '$IPAD_NAME_INPUT'"
    fi
fi

# Descarrega versão anterior, se existir
launchctl unload "$PLIST_DEST" 2>/dev/null || true

# Carrega o LaunchAgent
launchctl load -w "$PLIST_DEST"
echo "✓ LaunchAgent carregado."

echo ""
echo "=== Instalação concluída ==="
echo ""
echo "O script tentará conectar o iPad via Sidecar toda vez que você fizer login."
echo "Log em: $LOG_FILE"
echo ""
echo "Para testar agora, execute:"
echo "  bash \"$CONNECT_SCRIPT\""
echo ""
echo "Para criar o Shortcut 'Conectar iPad Sidecar' no macOS Monterey+:"
echo "  1. Abra o app 'Atalhos' (Shortcuts)"
echo "  2. Clique no '+' para criar novo atalho"
echo "  3. Busque a ação 'Usar como Display' ou 'Use as Display'"
echo "  4. Escolha seu iPad e salve como 'Conectar iPad Sidecar'"
