# Claude Code — global config i skille

Prywatne repozytorium jest jedynym źródłem prawdy dla globalnych instrukcji i skillów Claude Code. Instalatory synchronizują jego zawartość z lokalnym katalogiem konfiguracji.

## Zawartość
- CLAUDE.md — globalne zasady pracy;
- .claude/skills/ — skille zarządzane centralnie;
- install.sh / install.ps1 — instalacja, audyt i synchronizacja;
- update.sh / update.ps1 — fast-forward z Git i pełna synchronizacja;
- INSTRUKCJA.md — instrukcja instalacji.

## Skille
| Skill | Zastosowanie |
|---|---|
| koniec-sesji | zapis kontekstu i prompt wznowieniowy |
| php-mariadb | PHP, MariaDB/MySQL, SQL Server, JS i Bootstrap |
| environment-manager | audyt wersji, bibliotek, pakietów i usług |
| test-runner | rozpoznawanie i uruchamianie testów |
| project-bootstrap | przygotowanie środowiska projektu |

## Instalacja — Linux / WSL
    git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
    cd ~/claude-global-config
    chmod +x install.sh update.sh
    ./install.sh --audit
    ./install.sh

## Instalacja — Windows PowerShell
    git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
    cd "$HOME\claude-global-config"
    .\install.ps1 -Audit
    .\install.ps1

## Synchronizacja
- install.sh --audit / install.ps1 -Audit — tylko raport, bez zmian.
- install.sh --sync / install.ps1 -Sync — synchronizacja; po pokazaniu listy i potwierdzeniu usuwa dodatkowe katalogi skillów.
- update.sh / update.ps1 — pobiera zmiany przez git pull --ff-only i uruchamia pełną synchronizację.

Przed modyfikacją instalator tworzy backup katalogu skills i pliku CLAUDE.md. Zarządzane są wyłącznie CLAUDE.md oraz katalogi skillów bezpośrednio w ~/.claude/skills/ (lub CLAUDE_CONFIG_DIR). Synchronizacja nie usuwa pluginów, ustawień, uprawnień, historii ani innych danych Claude Code.

## Bezpieczeństwo
Audyt jest tylko do odczytu. Instalatory nie czyszczą systemu ani nie usuwają pakietów. Zmiany systemowe i globalne wymagają osobnej zgody. Nie zapisuj sekretów w repozytorium.
