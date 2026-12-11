# Instrukcja - Claude Code Global Config

## Wymagania

- Claude Code;
- Linux/WSL z Bash 4+, curl, tar i GNU coreutils albo Windows z PowerShell 5.1+.

## Instalacja (Linux / WSL)

Nie wymaga Node.js, npm ani klonowania repozytorium.

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Podgląd planowanych zmian bez modyfikowania plików:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

## Aktualizacja

Uruchom ponownie polecenie instalacyjne. Instalator pobierze najnowszą wersję i porówna skille z lokalną konfiguracją.

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

## Używanie w innym projekcie

Skille są instalowane globalnie. Po instalacji przejdź do dowolnego projektu i uruchom Claude Code:

```bash
cd ~/projekty/inny-projekt
claude
```

Nie trzeba kopiować skilli do repozytorium projektu.

## Katalog konfiguracji

Domyślny katalog to `~/.claude`. Jeśli używasz innego katalogu, ustaw `CLAUDE_CONFIG_DIR` przed uruchomieniem polecenia.

## Instalacja ze źródeł

Linux / WSL:

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh
./install.sh --audit
./install.sh
```

Windows PowerShell:

```powershell
git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
cd "$HOME\claude-global-config"
.\install.ps1 -Audit
.\install.ps1
```
