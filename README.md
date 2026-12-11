# Claude Code - globalna konfiguracja i skille

Repozytorium jest źródłem prawdy dla globalnych instrukcji i skillów Claude Code. Skille instalowane są w katalogu użytkownika Claude Code, więc są dostępne w każdym projekcie.

## Instalacja przez npm (zalecana)

Wymagany Node.js 18 lub nowszy oraz npm.

```bash
npm install --global claude-global-config
claude-global install
```

Możesz też używać aliasu `claude-global-config` zamiast `claude-global`.

## Komendy

| Komenda | Działanie |
|---|---|
| `claude-global install` | Interaktywnie instaluje lub aktualizuje globalne skille |
| `claude-global audit` | Pokazuje plan zmian bez modyfikowania plików |
| `claude-global update` | Aktualizuje pakiet npm, a następnie uruchamia instalator |
| `claude-global list` | Pokazuje skille dołączone do pakietu i zainstalowane lokalnie |
| `claude-global version` | Wyświetla wersję pakietu |

Instalator zachowuje dotychczasowe mechanizmy: manifest zarządzanych skilli, osobne pytania o usuwanie starych skilli, potwierdzenie planu, backup i staging. Skille spoza manifestu pozostają nietknięte.

## Dostępność w każdym projekcie

Instalacja jest globalna. Nie trzeba kopiować katalogu `.claude/skills` do poszczególnych repozytoriów ani uruchamiać instalatora ponownie.

```bash
cd ~/projekty/moj-projekt
claude
```

## Katalog konfiguracji

Domyślnie używany jest katalog `~/.claude`. Można go zmienić zmienną środowiskową `CLAUDE_CONFIG_DIR`.

## Instalacja ze źródeł (alternatywa)

Linux / WSL:

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh update.sh
./install.sh --audit
./install.sh
```

Windows PowerShell 5.1+:

```powershell
git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
cd "$HOME\claude-global-config"
.\install.ps1 -Audit
.\install.ps1
```

## Skille

- `koniec-sesji` - zapis kontekstu i prompt wznowieniowy;
- `php-mariadb` - PHP, MariaDB/MySQL, SQL Server, JavaScript i Bootstrap;
- `environment-manager` - audyt wersji, bibliotek, pakietów i usług;
- `test-runner` - rozpoznawanie i uruchamianie testów;
- `project-bootstrap` - przygotowanie środowiska projektu.

## Wymagania platformowe

Instalator npm uruchamia Bash na Linux/WSL oraz Windows PowerShell 5.1+ na Windows. Aktualizacja pakietu wymaga dostępu do npm registry. Instalacja ze źródeł pozostaje dostępna niezależnie od npm.
