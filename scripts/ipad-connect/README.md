# Conexão automática iPad ↔ MacBook (Sidecar)

Conecta o iPad como segundo display automaticamente toda vez que você fizer login no MacBook.

## Pré-requisitos

| Item | Requisito |
|------|-----------|
| macOS | Catalina 10.15 ou superior |
| iPadOS | 13 ou superior |
| Apple ID | O mesmo nos dois dispositivos |
| Conectividade | Wi-Fi + Bluetooth ativos **ou** cabo USB |
| iPad | Deve estar próximo e desbloqueado no momento do login |

> Para o Método via Shortcuts (mais confiável), use macOS Monterey 12+ ou Ventura 13+.

---

## Instalação rápida

```bash
# No Terminal do Mac:
cd scripts/ipad-connect
bash install.sh
```

O instalador vai perguntar o nome do seu iPad (ex: `iPad de Diego`) e configurar tudo automaticamente.

---

## Como funciona

Ao fazer login no MacBook, o `LaunchAgent` aguarda 30 segundos (tempo para Bluetooth/Wi-Fi estabilizarem) e executa `connect-ipad.sh`, que tenta conectar via Sidecar usando três métodos em sequência:

1. **macOS Shortcuts** — mais confiável no Monterey/Ventura. Requer criar um Shortcut manual (veja abaixo).
2. **Control Center via AppleScript** — funciona sem configuração extra no Big Sur+.
3. **Menu Bar via AppleScript** — fallback para Catalina/Big Sur antigos.

Se todas as tentativas falharem, uma mensagem é registrada no log e você pode conectar manualmente.

---

## Criar o Shortcut (Método 1 — recomendado)

No macOS Monterey ou superior:

1. Abra o app **Atalhos** (Shortcuts)
2. Clique em **+** para criar novo atalho
3. Na barra de busca de ações, procure **"Usar como Display"** (ou *"Use as Display"* em inglês)
4. Selecione seu iPad na ação
5. Salve o atalho com o nome exato: **`Conectar iPad Sidecar`**

Teste no Terminal:
```bash
shortcuts run "Conectar iPad Sidecar"
```

---

## Personalização

Edite o arquivo `~/Library/LaunchAgents/com.user.ipad-sidecar.plist` e ajuste:

```xml
<key>IPAD_NAME</key>
<string>iPad de Diego</string>          <!-- nome exato do seu iPad -->

<key>SHORTCUTS_NAME</key>
<string>Conectar iPad Sidecar</string>  <!-- nome do Shortcut criado -->
```

Após editar, recarregue:
```bash
launchctl unload ~/Library/LaunchAgents/com.user.ipad-sidecar.plist
launchctl load -w ~/Library/LaunchAgents/com.user.ipad-sidecar.plist
```

---

## Testar manualmente

```bash
bash scripts/ipad-connect/connect-ipad.sh
```

Ver o log:
```bash
cat ~/.ipad-connect.log
```

---

## Desinstalar

```bash
bash scripts/ipad-connect/uninstall.sh
```

---

## Solução de problemas

| Problema | Solução |
|----------|---------|
| iPad não aparece no Sidecar | Verifique se ambos estão com o mesmo Apple ID e Handoff ativado em *Preferências do Sistema → General* |
| Script falha silenciosamente | Veja `~/.ipad-connect.log` para detalhes |
| Conecta mas desconecta logo | Desative o modo de repouso do iPad em *Ajustes → Tela e Brilho* |
| Erro de permissão no AppleScript | Vá em *Privacidade e Segurança → Automação* e permita o Terminal/Script |
