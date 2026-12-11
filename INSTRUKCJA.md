# Instrukcja - Claude Code Global Config

## 1. Przeznaczenie

Repozytorium udostepnia globalne instrukcje i skille Claude Code. Po instalacji skille sa dostepne w kazdym projekcie uzytkownika, bez koniecznosci kopiowania ich do poszczegolnych repozytoriow.

Skille obejmuja backend, frontend, design system, bazy danych, DevOps i testowanie. Podzial modeli Haiku/Sonnet/Opus opisuje [polityka doboru modeli](MODEL_ROUTING.md).

Dokumentacja:
- [README - PL](README.md)
- [README - EN](README.en.md)
- [Detailed instructions - EN](INSTRUKCJA.en.md)
- [Polityka doboru modeli Claude](MODEL_ROUTING.md)

## 2. Wymagania

- zainstalowany Claude Code;
- Linux/WSL: Bash 4+, curl, tar i GNU coreutils;
- Windows: PowerShell 5.1+.

## 3. Instalacja

### Linux / WSL

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Podglad planowanych zmian bez modyfikowania plikow:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

### Windows PowerShell

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

Instalator pobiera aktualne repozytorium do katalogu tymczasowego, prezentuje plan zmian i wymaga potwierdzenia przed modyfikacja plikow.

Podglad planowanych zmian bez instalowania:

```powershell
$script = Join-Path $env:TEMP 'claude-global-config-install.ps1'
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1' -OutFile $script
& $script -Audit
```

## 4. Aktualizacja

### Bez lokalnego klona (zalecane)

Uruchom ponownie polecenie instalacyjne. Pobierze ono aktualna wersje repozytorium i zaktualizuje skille zarzadzane przez pakiet.

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

### Z lokalnego klona

Jesli repozytorium jest juz sklonowane, uzyj aktualizatora. Sprawdzi on, czy aktywna jest galaz `main` i czy katalog roboczy jest czysty. Nastepnie wykona `git pull --ff-only` i uruchomi instalator.

Linux / WSL:

```bash
cd ~/claude-global-config
./update.sh
```

Windows PowerShell:

```powershell
Set-Location "$HOME\claude-global-config"
.\update.ps1
```

### Audyt lokalnego klona

Audyt porownuje pliki z lokalnego klona z konfiguracja zainstalowana. Nie wykonuje `git pull` i nie modyfikuje plikow.

Linux / WSL: `./update.sh --audit`

Windows PowerShell: `./update.ps1 -Audit`

Aby sprawdzic najnowsza wersje z GitHuba bez instalowania, uzyj zdalnego instalatora z parametrem `--audit` (Linux) lub `-Audit` (PowerShell), zgodnie z poleceniami w sekcji instalacji.

## 5. Uzywanie w projektach

Po instalacji przejdz do katalogu dowolnego projektu i uruchom Claude Code:

```bash
cd ~/projekty/nazwa-projektu
claude
```

Skille sa instalowane globalnie. Nie trzeba kopiowac katalogu `.claude/skills` do repozytorium projektu.

## 6. Katalog konfiguracji

Domyslny katalog konfiguracji Claude Code to `~/.claude`.

Aby uzyc innej lokalizacji, ustaw zmienna srodowiskowa `CLAUDE_CONFIG_DIR` przed uruchomieniem instalatora lub Claude Code.

## 7. Instalacja ze zrodel

### Linux / WSL

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh update.sh
./install.sh --audit
./install.sh
```

### Windows PowerShell

```powershell
git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
Set-Location "$HOME\claude-global-config"
.\install.ps1 -Audit
.\install.ps1
```

## 8. Deinstalacja

### Linux / WSL

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.sh | bash
```

### Windows PowerShell

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.ps1 | iex
```

Deinstalator usuwa wylacznie skille wymienione w manifeście pakietu. Przed usunieciem tworzy kopie zapasowa i wymaga potwierdzenia. Nie usuwa globalnego pliku `CLAUDE.md` ani skilli spoza manifestu.

## 9. Dostepne skille

- `design-system` - uniwersalny system projektowy, tokeny, wspolne komponenty, szablony, spojnosc UI oraz wzorce interfejsow zalezne od rol i uprawnien;
- `backend` - standardy PHP 8+, endpointow HTTP/API, logiki biznesowej, walidacji, uwierzytelniania, autoryzacji i bezpieczenstwa backendu;
- `frontend` - standardy HTML, vanilla JavaScript, najnowszego stabilnego Bootstrap, CSS, dostepnosci, formularzy i interakcji asynchronicznych;
- `database` - standardy MariaDB, MySQL, Microsoft SQL Server i PDO, bezpieczenstwa SQL, transakcji, migracji, indeksow i wydajnosci;
- `devops` - Linux, SSH, sieci, DNS, TLS, Docker, CI/CD, wdrozenia, monitoring, kopie zapasowe i niezawodnosc infrastruktury;
- `testing` - proporcjonalne testy jednostkowe, integracyjne, API, E2E i regresyjne bez niepotrzebnego rozbudowywania zestawu testow;
- `end-session` - zapis i aktualizacja `PROJECT_CONTEXT.md` oraz przygotowanie przekazania pracy;
- `start-session` - odczyt kontekstu, weryfikacja stanu projektu i wznowienie pracy;
- `environment-manager` - audyt srodowiska, wersji i zaleznosci;
- `test-runner` - rozpoznawanie i uruchamianie testow;
- `project-environment-provisioning` - analiza techniczna i kontrolowane przygotowanie srodowisk projektowych.

## 10. Agenci specjalistyczni

Instalator kopiuje definicje subagentow z `.claude/agents/` do `~/.claude/agents/` (lub `CLAUDE_CONFIG_DIR/agents`). Dostepni agenci: `technical-advisor` (Opus), `code-reviewer` (Sonnet), `database-reviewer` (Sonnet), `security-reviewer` (Sonnet) i `performance-analyst` (Sonnet). Opisy i instrukcje agentow sa po angielsku. Agenci specjalistyczni pre-loaduja tylko przypisane im skille przez `skills:`; `technical-advisor` nie ma obowiazkowego preloadu. Glowna sesja ma proaktywnie delegowac pasujace zadania do najlepszego agenta, ale wybor agenta pozostaje heurystyczny i zalezy od Claude Code. Narzedzia agentow sa ograniczone do odczytu, a `permissionMode: plan` blokuje wykonywanie zmian. Pozostale lokalne definicje agentow sa zachowywane. Szczegoly i zasady routingu opisuje [MODEL_ROUTING.md](MODEL_ROUTING.md).

## 11. Dobor modeli

Domyslnie glowna sesja korzysta z Opus. Haiku sluzy do rutynowych operacji, Sonnet do niezaleznych przegladow i analiz technicznych, a Opus do zlozonych decyzji i doradztwa architektonicznego. Technical advisor powinien byc uruchamiany na Opus. Pelna polityka: [MODEL_ROUTING.md](MODEL_ROUTING.md).

## 11. Zarzadzanie kontekstem sesji

- `/end-session` aktualizuje `PROJECT_CONTEXT.md` w katalogu glownym projektu.
- `/start-session` odczytuje ten plik, sprawdza aktualny stan projektu i wraca do nierozpoczetych zadan.
- Wbudowane `/compact` kompresuje kontekst rozmowy w trakcie pracy; nie resetuje licznika zuzycia tokenow ani limitu planu.
- `/clear` rozpoczyna nowa rozmowe bez dotychczasowego kontekstu. Przed jego uzyciem warto uruchomic `/end-session`.

## 12. Bezpieczenstwo i zakres operacji

Instalator i deinstalator prezentuja plan dzialania i wymagaja potwierdzenia przed modyfikacja plikow. Deinstalator usuwa tylko skille zarzadzane przez ten pakiet.

Nie nalezy traktowac instalacji skilli jako zgody na zmiany systemowe, operacje na bazach danych, modyfikacje uslug ani wdrozenia aplikacji.
