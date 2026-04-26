#!/bin/bash
# Conecta o iPad como display via Sidecar ao iniciar o macOS.
# Requer: macOS Catalina+ e iPadOS 13+, mesmo Apple ID nos dois dispositivos.

IPAD_NAME="${IPAD_NAME:-}"   # Ex: "iPad de Diego" — deixe vazio para tentar qualquer iPad
LOG_FILE="$HOME/.ipad-connect.log"
MAX_RETRIES=3
RETRY_DELAY=15  # segundos entre tentativas

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

# Verifica se está rodando no macOS
if [[ "$(uname)" != "Darwin" ]]; then
    log "ERRO: Este script requer macOS."
    exit 1
fi

# Verifica se o processo de Sidecar já está ativo
if pgrep -x "sidecarRelay" &>/dev/null; then
    log "Sidecar já está ativo."
    exit 0
fi

log "Iniciando tentativa de conexão com iPad via Sidecar..."

# ─── Método 1: macOS Shortcuts (Monterey 12+ / Ventura 13+) ───────────────────
try_shortcuts() {
    if ! command -v shortcuts &>/dev/null; then
        return 1
    fi

    log "Tentando via macOS Shortcuts..."

    # Tenta shortcut com o nome configurado ou genérico
    local shortcut_name="${SHORTCUTS_NAME:-Conectar iPad Sidecar}"
    if shortcuts run "$shortcut_name" 2>/dev/null; then
        log "Conectado via Shortcuts: '$shortcut_name'"
        return 0
    fi
    return 1
}

# ─── Método 2: AppleScript — Control Center (Big Sur 11+ / Monterey 12+) ──────
try_applescript_control_center() {
    log "Tentando via Control Center (AppleScript)..."

    local ipad_filter=""
    if [[ -n "$IPAD_NAME" ]]; then
        ipad_filter="if name of theItem contains \"$IPAD_NAME\" then"
    else
        ipad_filter="if true then"  # aceita qualquer iPad listado
    fi

    osascript 2>>"$LOG_FILE" <<APPLESCRIPT
set ipadConnected to false

tell application "System Events"
    tell process "ControlCenter"
        try
            -- Abre o Control Center
            click menu bar item "Control Center" of menu bar 1
            delay 1.5

            -- Clica em "Espelhamento de Tela" / "Screen Mirroring"
            set ccWindow to window 1
            repeat with btn in buttons of ccWindow
                set btnName to name of btn
                if btnName contains "Espelhamento" or btnName contains "Screen Mirroring" or btnName contains "AirPlay" then
                    click btn
                    delay 1.5
                    exit repeat
                end if
            end repeat

            -- Procura o iPad na lista e clica
            repeat with theItem in UI elements of window 1
                try
                    set itemName to name of theItem
                    $ipad_filter
                        if itemName contains "iPad" then
                            click theItem
                            set ipadConnected to true
                            exit repeat
                        end if
                    end if
                end try
            end repeat

            -- Fecha o Control Center se não conectou
            if not ipadConnected then
                key code 53  -- ESC
            end if
        end try
    end tell
end tell

if ipadConnected then
    return "ok"
else
    error "iPad não encontrado na lista do Control Center"
end if
APPLESCRIPT
}

# ─── Método 3: AppleScript — Menu Bar Extra (Catalina 10.15 / Big Sur) ────────
try_applescript_menubar() {
    log "Tentando via ícone na barra de menus (AppleScript)..."

    osascript 2>>"$LOG_FILE" <<APPLESCRIPT
tell application "System Events"
    tell process "SystemUIServer"
        set connectedToIPad to false
        set allItems to menu bar items of menu bar 1

        repeat with anItem in allItems
            try
                set itemDesc to description of anItem
                if itemDesc contains "Sidecar" or itemDesc contains "iPad" then
                    click anItem
                    delay 1
                    -- Clica na primeira opção (conectar)
                    set firstMenuItem to menu item 1 of menu 1 of anItem
                    click firstMenuItem
                    set connectedToIPad to true
                    exit repeat
                end if
            end try
        end repeat

        if not connectedToIPad then
            error "Ícone Sidecar não encontrado na barra de menus"
        end if
    end tell
end tell
APPLESCRIPT
}

# ─── Loop de tentativas ────────────────────────────────────────────────────────
attempt=0
while [[ $attempt -lt $MAX_RETRIES ]]; do
    attempt=$((attempt + 1))
    log "Tentativa $attempt de $MAX_RETRIES..."

    if try_shortcuts; then
        log "Sucesso (Shortcuts)."
        exit 0
    fi

    if try_applescript_control_center; then
        log "Sucesso (Control Center)."
        exit 0
    fi

    if try_applescript_menubar; then
        log "Sucesso (Menu Bar)."
        exit 0
    fi

    if [[ $attempt -lt $MAX_RETRIES ]]; then
        log "Aguardando ${RETRY_DELAY}s antes da próxima tentativa..."
        sleep "$RETRY_DELAY"
    fi
done

log "AVISO: Não foi possível conectar o iPad automaticamente. Conecte manualmente."
exit 1
