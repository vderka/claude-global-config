# Instrukcja — Claude Code Global Config

## Wymagania
Git z dostępem do prywatnego repozytorium vderka/claude-global-config, Claude Code oraz Bash 4+ z GNU coreutils/find (Linux/WSL) lub PowerShell 5.1+ (Windows).

## Pierwsza instalacja — Linux / WSL
    git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
    cd ~/claude-global-config
    chmod +x install.sh update.sh
    ./install.sh --audit
    ./install.sh

## Pierwsza instalacja — Windows PowerShell
    git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
    cd "$HOME\claude-global-config"
    .\install.ps1 -Audit
    .\install.ps1

## Aktualizacja
Linux / WSL: ./update.sh
Windows: .\update.ps1

Aktualizacja wykonuje git pull --ff-only i uruchamia bezpieczny instalator. Jeśli Git nie może wykonać fast-forward, instalacja nie zostanie uruchomiona.

## Audyt
- Linux: ./install.sh --audit
- Windows: .\install.ps1 -Audit

Audyt wyświetla brakujące lub różniące się pliki zarządzane oraz dodatkowe lokalne skille. Nie tworzy katalogów, backupów ani nie zapisuje plików.

## Zakres instalacji
Instalator kopiuje CLAUDE.md i skille znajdujące się w repozytorium do ~/.claude/ (lub CLAUDE_CONFIG_DIR). Istniejące skille o tych samych nazwach są aktualizowane po utworzeniu backupu. Dodatkowe lokalne skille, których nie ma w repozytorium, pozostają bez zmian.

Opcja --sync / -Sync jest zachowana dla zgodności ze starszymi instrukcjami, ale nie usuwa żadnych dodatkowych katalogów.

Instalator nie usuwa pluginów, ustawień, uprawnień, historii ani innych danych Claude Code. Jeśli konfiguracja jest już zgodna, instalator nie tworzy backupu i nie wykonuje zapisów.

## Skille
- koniec-sesji — zapis kontekstu i prompt wznowieniowy;
- php-mariadb — PHP, bazy danych i frontend;
- environment-manager — audyt środowiska lokalnego;
- test-runner — dobór i uruchamianie testów;
- project-bootstrap — przygotowanie środowiska projektu.

Po instalacji rozpocznij nową sesję Claude Code. Prywatne repozytorium wymaga skonfigurowanego uwierzytelnienia GitHub.
