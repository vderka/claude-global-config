# Instrukcja - Claude Code Global Config

## Wymagania

Git, Claude Code oraz Bash 4+ z GNU coreutils (Linux/WSL) lub PowerShell 5.1+ (Windows).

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

Linux / WSL: `./update.sh`

Windows PowerShell: `.\update.ps1`

Aktualizatory wymagają gałęzi `main` i czystego katalogu roboczego. Wykonują `git pull --ff-only origin main`, a następnie uruchamiają interaktywny instalator. Jeśli pull nie powiedzie się, instalator nie zostanie uruchomiony.

## Audyt

- Linux: `./install.sh --audit`
- Windows: `.\install.ps1 -Audit`

Audyt pokazuje planowane aktualizacje, nieaktualne skille zarządzane i lokalne skille spoza manifestu. Nie zapisuje plików i niczego nie usuwa.

## Interaktywny instalator

Podczas instalacji zobaczysz:
- nowe i aktualizowane skille;
- skille zapisane w manifeście, których nie ma już w repozytorium;
- lokalne skille spoza manifestu, które zostaną zachowane;
- informację, czy zmieni się `CLAUDE.md`.

Dla każdego nieaktualnego skilla instalator zada osobne pytanie o usunięcie. Odpowiedz `t` lub `tak`, aby usunąć. Pusta odpowiedź lub `n` oznacza pozostawienie. Na końcu instalator pokazuje podsumowanie i prosi o potwierdzenie całego planu.

Przed zapisaniem zmian powstaje kopia zapasowa. Skille są przygotowywane w katalogu tymczasowym, a dopiero później podmieniany jest katalog docelowy. W razie błędu skrypt podejmuje próbę przywrócenia poprzedniego katalogu skillów.

## Manifest i zakres usuwania

Manifest `.claude-global-config-managed-skills` przechowuje nazwy skillów zarządzanych przez instalator. Tylko skille wymienione w tym manifeście mogą zostać uznane za nieaktualne i przedstawione do usunięcia. Skille spoza manifestu pozostają nietknięte. Brak manifestu nie oznacza, że wszystkie lokalne skille są zarządzane.

## Skille

- `koniec-sesji` - zapis kontekstu i prompt wznowieniowy;
- `php-mariadb` - PHP, bazy danych i frontend;
- `environment-manager` - audyt środowiska lokalnego;
- `test-runner` - dobór i uruchamianie testów;
- `project-bootstrap` - przygotowanie środowiska projektu.

Po instalacji rozpocznij nową sesję Claude Code.
