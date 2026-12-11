# Claude Code — global config i skille

Prywatne repozytorium jest źródłem prawdy dla globalnych instrukcji i skillów Claude Code. Instalatory kopiują skille zarządzane przez repozytorium do lokalnej konfiguracji, pozostawiając pozostałe lokalne skille bez zmian.

## Zawartość
- CLAUDE.md — globalne zasady pracy;
- .claude/skills/ — skille zarządzane centralnie;
- install.sh / install.ps1 — instalacja, audyt i opcjonalne czyszczenie nieaktualnych skilli;
- update.sh / update.ps1 — fast-forward z Git i bezpieczna instalacja;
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

## Aktualizacja
- Linux / WSL: ./update.sh
- Windows: .\update.ps1

Aktualizatory wykonują git pull --ff-only, a następnie uruchamiają instalator. W razie konfliktu lub braku możliwości fast-forward aktualizacja zatrzymuje się.

## Audyt i synchronizacja
- install.sh --audit / install.ps1 -Audit — raport bez tworzenia katalogów i bez zapisu.
- install.sh / install.ps1 — kopiuje lub aktualizuje skille zarządzane przez repozytorium oraz CLAUDE.md.
- install.sh --audit --prune / install.ps1 -Audit -Prune — pokazuje, które nieaktualne skille zostałyby usunięte.
- install.sh --prune / install.ps1 -Prune — aktualizuje skille i usuwa wyłącznie nieaktualne skille zapisane wcześniej w manifeście.
- --sync / -Sync pozostaje aliasem bezpiecznej instalacji; nie usuwa skilli.
- Dodatkowe katalogi skillów, których nie ma w repozytorium ani w manifeście, pozostają bez zmian.

Instalator zapisuje manifest `.claude-global-config-managed-skills` w katalogu docelowym. Przy zwykłej instalacji zachowuje w nim historię nazw zarządzanych skilli, dzięki czemu późniejszy tryb `--prune` może rozpoznać skille usunięte z repozytorium. Tryb `--prune` tworzy backup przed usuwaniem. Jeśli manifestu jeszcze nie ma, starsze skille nie są automatycznie uznawane za zarządzane — pierwsza instalacja zapisuje manifest bez usuwania istniejących dodatkowych katalogów.

Przed nadpisaniem istniejącej konfiguracji instalator tworzy kopię zapasową. Jeśli nie ma różnic, nie tworzy backupu ani nie wykonuje zapisów. Zakres zarządzania obejmuje CLAUDE.md i katalogi skillów zapisane w manifeście. Instalator nie usuwa pluginów, ustawień, uprawnień, historii ani lokalnych skillów spoza manifestu.

## Bezpieczeństwo
Audyt jest tylko do odczytu. Instalatory nie instalują pakietów systemowych i nie wykonują operacji na serwerach. Nie zapisuj sekretów, tokenów ani kluczy prywatnych w repozytorium.
