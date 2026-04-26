#!/bin/bash
# Remove o LaunchAgent de conexão automática do iPad.

PLIST="$HOME/Library/LaunchAgents/com.user.ipad-sidecar.plist"

if [[ ! -f "$PLIST" ]]; then
    echo "LaunchAgent não encontrado. Nada a remover."
    exit 0
fi

launchctl unload -w "$PLIST" 2>/dev/null || true
rm -f "$PLIST"
echo "✓ LaunchAgent removido."
echo "O iPad não será mais conectado automaticamente ao fazer login."
