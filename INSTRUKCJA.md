# Instrukcja - Claude Code Global Config

## Wymagania
Git z dostepem do prywatnego repozytorium vderka/claude-global-config, Claude Code oraz Bash 4+ z GNU coreutils/find (Linux/WSL) lub PowerShell 5.1+ (Windows).

## Pierwsza instalacja - Linux / WSL
    git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
    cd ~/claude-global-config
    chmod +x install.sh update.sh
    ./install.sh --audit
    ./install.sh

## Pierwsza instalacja - Windows PowerShell
    git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
    cd "$HOME\claude-global-config"
    .\install.ps1 -Audit
    .\install.ps1

## Aktualizacja
Linux / WSL: ./update.sh
Windows: .\update.ps1

Aktualizacja wykonuje git pull --ff-only i uruchamia bezpieczny instalator. Jesli Git nie moze wykonac fast-forward, instalacja nie zostanie uruchomiona.

## Audyt
- Linux: ./install.sh --audit
- Windows: .\install.ps1 -Audit

Audyt wyswietla brakujace lub rozniace sie pliki zarzadzane oraz dodatkowe lokalne skille. Nie tworzy katalogow, backupow ani nie zapisuje plikow.

## Zakres instalacji
Instalator kopiuje CLAUDE.md i skille znajdujace sie w repozytorium do ~/.claude/ (lub CLAUDE_CONFIG_DIR). Istniejace skille o tych samych nazwach sa aktualizowane po utworzeniu backupu. Dodatkowe lokalne skille, ktorych nie ma w repozytorium, pozostaja bez zmian.

Opcja --sync / -Sync jest zachowana dla zgodnosci ze starszymi instrukcjami, ale nie usuwa zadnych dodatkowych katalogow.

Instalator nie usuwa pluginow, ustawien, uprawnien, historii ani innych danych Claude Code. Jesli konfiguracja jest juz zgodna, instalator nie tworzy backupu i nie wykonuje zapisow.

## Skille
- koniec-sesji - zapis kontekstu i prompt wznowieniowy;
- php-mariadb - PHP, bazy danych i frontend;
- environment-manager - audyt srodowiska lokalnego;
- test-runner - dobor i uruchamianie testow;
- project-bootstrap - przygotowanie srodowiska projektu.

Po instalacji rozpocznij nowa sesje Claude Code. Prywatne repozytorium wymaga skonfigurowanego uwierzytelnienia GitHub.
