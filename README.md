# Claude Code - global config i skille

Prywatne repozytorium jest zrodlem prawdy dla globalnych instrukcji i skillow Claude Code. Instalatory kopiuja skille zarzadzane przez repozytorium do lokalnej konfiguracji, pozostawiajac pozostale lokalne skille bez zmian.

## Zawartosc
- CLAUDE.md - globalne zasady pracy;
- .claude/skills/ - skille zarzadzane centralnie;
- install.sh / install.ps1 - instalacja, audyt i opcjonalne czyszczenie nieaktualnych skilli;
- update.sh / update.ps1 - fast-forward z Git i bezpieczna instalacja;
- INSTRUKCJA.md - instrukcja instalacji.

## Skille
| Skill | Zastosowanie |
|---|---|
| koniec-sesji | zapis kontekstu i prompt wznowieniowy |
| php-mariadb | PHP, MariaDB/MySQL, SQL Server, JS i Bootstrap |
| environment-manager | audyt wersji, bibliotek, pakietow i uslug |
| test-runner | rozpoznawanie i uruchamianie testow |
| project-bootstrap | przygotowanie srodowiska projektu |

## Instalacja - Linux / WSL
    git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
    cd ~/claude-global-config
    chmod +x install.sh update.sh
    ./install.sh --audit
    ./install.sh

## Instalacja - Windows PowerShell
    git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
    cd "$HOME\claude-global-config"
    .\install.ps1 -Audit
    .\install.ps1

## Aktualizacja
- Linux / WSL: ./update.sh
- Windows: .\update.ps1

Aktualizatory wykonuja git pull --ff-only, a nastepnie uruchamiaja instalator. W razie konfliktu lub braku mozliwosci fast-forward aktualizacja zatrzymuje sie.

## Audyt i synchronizacja
- install.sh --audit / install.ps1 -Audit - raport bez tworzenia katalogow i bez zapisu.
- install.sh / install.ps1 - kopiuje lub aktualizuje skille zarzadzane przez repozytorium oraz CLAUDE.md.
- install.sh --audit --prune / install.ps1 -Audit -Prune - pokazuje, ktore nieaktualne skille zostalyby usuniete.
- install.sh --prune / install.ps1 -Prune - aktualizuje skille i usuwa wylacznie nieaktualne skille zapisane wczesniej w manifescie.
- --sync / -Sync pozostaje aliasem bezpiecznej instalacji; nie usuwa skilli.
- Dodatkowe katalogi skillow, ktorych nie ma w repozytorium ani w manifescie, pozostaja bez zmian.

Instalator zapisuje manifest `.claude-global-config-managed-skills` w katalogu docelowym. Przy zwyklej instalacji zachowuje w nim historie nazw zarzadzanych skilli, dzieki czemu pozniejszy tryb `--prune` moze rozpoznac skille usuniete z repozytorium. Tryb `--prune` tworzy backup przed usuwaniem. Jesli manifestu jeszcze nie ma, starsze skille nie sa automatycznie uznawane za zarzadzane - pierwsza instalacja zapisuje manifest bez usuwania istniejacych dodatkowych katalogow.

Przed nadpisaniem istniejacej konfiguracji instalator tworzy kopie zapasowa. Jesli nie ma roznic, nie tworzy backupu ani nie wykonuje zapisow. Zakres zarzadzania obejmuje CLAUDE.md i katalogi skillow zapisane w manifescie. Instalator nie usuwa pluginow, ustawien, uprawnien, historii ani lokalnych skillow spoza manifestu.

## Bezpieczenstwo
Audyt jest tylko do odczytu. Instalatory nie instaluja pakietow systemowych i nie wykonuja operacji na serwerach. Nie zapisuj sekretow, tokenow ani kluczy prywatnych w repozytorium.
