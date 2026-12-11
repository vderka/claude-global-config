# Claude Code - globalna konfiguracja i skille

Repozytorium jest źródłem prawdy dla globalnych instrukcji i skillów Claude Code. Instalatory aktualizują skille zarządzane przez repozytorium, pozostawiając pozostałe lokalne skille bez zmian.

## Zawartość

- `CLAUDE.md` - globalne zasady pracy;
- `.claude/skills/` - skille zarządzane centralnie;
- `install.sh` / `install.ps1` - interaktywny instalator i audyt;
- `update.sh` / `update.ps1` - bezpieczna aktualizacja z gałęzi `main`;
- `INSTRUKCJA.md` - instrukcja instalacji.

## Instalacja

### Linux / WSL

    git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
    cd ~/claude-global-config
    chmod +x install.sh update.sh
    ./install.sh --audit
    ./install.sh

### Windows PowerShell 5.1+

    git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
    cd "$HOME\claude-global-config"
    .\install.ps1 -Audit
    .\install.ps1

## Aktualizacja

- Linux / WSL: `./update.sh`
- Windows: `.\update.ps1`

Aktualizatory działają wyłącznie na gałęzi `main`, wymagają czystego katalogu roboczego i wykonują `git pull --ff-only origin main`. Nie wykonają pulla, jeśli wykryją lokalne zmiany lub inną gałąź.

## Jak działa instalator

1. Porównuje skille w repozytorium z lokalnymi.
2. Pokazuje nowe i aktualizowane skille, skille zarządzane wcześniej, których nie ma już w repozytorium, oraz dodatkowe skille lokalne.
3. Dla każdego nieaktualnego skilla zarządzanego pyta osobno, czy go usunąć. Domyślna odpowiedź to pozostawienie.
4. Pokazuje podsumowanie i wymaga potwierdzenia całego planu.
5. Tworzy kopię zapasową, przygotowuje zmiany w katalogu tymczasowym i dopiero potem podmienia katalog skillów.

Skille spoza manifestu nigdy nie są usuwane ani nadpisywane przez instalator. Jeśli manifest nie istnieje, istniejące katalogi nie są automatycznie uznawane za zarządzane. Usuwanie jest możliwe tylko dla nazw zapisanych w manifeście.

## Audyt

- Linux: `./install.sh --audit`
- Windows: `.\install.ps1 -Audit`

Audyt jest tylko do odczytu: nie tworzy katalogów, backupów ani plików. Nie pyta o usuwanie i nie modyfikuje konfiguracji.

## Skille

| Skill | Zastosowanie |
|---|---|
| `koniec-sesji` | zapis kontekstu i prompt wznowieniowy |
| `php-mariadb` | PHP, MariaDB/MySQL, SQL Server, JavaScript i Bootstrap |
| `environment-manager` | audyt wersji, bibliotek, pakietów i usług |
| `test-runner` | rozpoznawanie i uruchamianie testów |
| `project-bootstrap` | przygotowanie środowiska projektu |

## Bezpieczeństwo

Instalator nie usuwa pluginów, ustawień, uprawnień, historii ani skillów spoza manifestu. Backup pozostaje w katalogu konfiguracji. Nie zapisuj sekretów, tokenów ani kluczy prywatnych w repozytorium.
