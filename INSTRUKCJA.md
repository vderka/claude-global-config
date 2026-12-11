# Instrukcja — Claude Code Global Config

## Wymagania
Git z dostępem do prywatnego repozytorium vderka/claude-global-config, Claude Code oraz Bash (Linux/macOS/WSL) lub PowerShell 5.1+ (Windows).

## Pierwsza instalacja — Linux/macOS/WSL
    git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
    cd ~/claude-global-config
    chmod +x install.sh update.sh
    ./install.sh --audit
    ./install.sh

Pełna synchronizacja (usuwa dodatkowe lokalne katalogi skillów po pokazaniu listy i utworzeniu backupu):
    ./install.sh --sync

## Pierwsza instalacja — Windows PowerShell
    git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
    cd "$HOME\claude-global-config"
    .\install.ps1 -Audit
    .\install.ps1

Pełna synchronizacja:
    .\install.ps1 -Sync

## Aktualizacja
Linux/macOS/WSL: ./update.sh
Windows: .\update.ps1
Aktualizacja wykonuje git pull --ff-only i pełną synchronizację. Dodatkowe katalogi skillów są wypisane; instalator pyta o potwierdzenie.

## Audyt
--audit / -Audit wyłącznie pokazuje różnice. Nie zapisuje i nie usuwa plików.

## Zakres
Zarządzane są CLAUDE.md oraz katalogi skillów bezpośrednio w ~/.claude/skills/ (lub CLAUDE_CONFIG_DIR). Synchronizacja może usunąć dodatkowe katalogi skillów wyłącznie po potwierdzeniu. Nie usuwa pluginów, ustawień, uprawnień, historii ani innych danych Claude Code.

## Skille
- koniec-sesji — zapis kontekstu i prompt wznowieniowy;
- php-mariadb — PHP, bazy danych i frontend;
- environment-manager — audyt środowiska lokalnego;
- test-runner — dobór i uruchamianie testów;
- project-bootstrap — przygotowanie środowiska projektu.

Po instalacji rozpocznij nową sesję Claude Code. Prywatne repozytorium wymaga skonfigurowanego uwierzytelnienia GitHub.
