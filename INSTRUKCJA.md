# Instrukcja - Claude Code Global Config

## Wymagania

- Node.js 18+ i npm - dla instalacji przez npm;
- Claude Code;
- Linux/WSL z Bash 4+ i GNU coreutils albo Windows z PowerShell 5.1+.

## Instalacja przez npm

```bash
npm install --global claude-global-config
claude-global audit
claude-global install
```

Polecenie `audit` pokazuje plan bez zmian na dysku. Polecenie `install` uruchamia interaktywny instalator.

## Używanie w innym projekcie

Skille są instalowane globalnie. Po instalacji przejdź do dowolnego projektu i uruchom Claude Code:

```bash
cd ~/projekty/inny-projekt
claude
```

Nie trzeba kopiować skilli do repozytorium projektu.

## Aktualizacja

```bash
claude-global update
```

Komenda aktualizuje globalny pakiet npm, a następnie uruchamia instalator z nowej wersji. Instalator ponownie porównuje skille i wymaga potwierdzenia planu zmian.

## Pozostałe komendy

- `claude-global list` - lista skillów dołączonych do pakietu i zainstalowanych;
- `claude-global version` - wersja pakietu;
- `claude-global --help` - pomoc.

## Katalog konfiguracji

Domyślny katalog to `~/.claude`. Jeśli używasz innego katalogu, ustaw `CLAUDE_CONFIG_DIR` przed uruchomieniem komendy.

## Instalacja bez npm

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
