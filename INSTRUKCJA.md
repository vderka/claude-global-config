# Instrukcja – Claude Code Global Config

## 1. Przeznaczenie

Repozytorium udostępnia globalne instrukcje i skille Claude Code. Po instalacji skille są dostępne w każdym projekcie użytkownika, bez konieczności kopiowania ich do poszczególnych repozytoriów.

Skille obejmują backend, frontend, design system, bazy danych, DevOps i testowanie. Podział modeli Haiku/Sonnet/Opus opisuje [polityka doboru modeli](MODEL_ROUTING.md).

Dokumentacja:
- [README – PL](README.md)
- [README – EN](README.en.md)
- [Instrukcja szczegółowa – EN](INSTRUKCJA.en.md)
- [Polityka doboru modeli Claude](MODEL_ROUTING.md)
- [Komendy operacyjne Claude Code](COMMANDS.md)

## 2. Wymagania

- zainstalowany Claude Code;
- Linux/WSL: Bash 4+, curl, tar i GNU coreutils;
- Windows: PowerShell 5.1+.

## 3. Instalacja

### Linux / WSL

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Podgląd planowanych zmian bez modyfikowania plików:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

### Windows PowerShell

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

Instalator pobiera aktualne repozytorium do katalogu tymczasowego, prezentuje plan zmian i wymaga potwierdzenia przed modyfikacją plików. Polecenie działa bez ręcznej zmiany `ExecutionPolicy`.

Podgląd planowanych zmian bez instalowania:

```powershell
$source = (irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1) -join "`n"
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Audit
```

## 4. Aktualizacja

### Bez lokalnego klona (zalecane)

Uruchom ponownie polecenie instalacyjne. Pobierze ono aktualną wersję repozytorium i zaktualizuje skille zarządzane przez pakiet.

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

### Z lokalnego klona

Jeśli repozytorium jest już sklonowane, najpierw pobierz najnowsze zmiany, a następnie uruchom instalator.

Linux / WSL:

```bash
cd ~/claude-global-config
git pull --ff-only origin main
./install.sh
```

Windows PowerShell:

```powershell
Set-Location "$HOME\claude-global-config"
git pull --ff-only origin main
.\install.ps1
```

### Audyt lokalnego klona

Audyt porównuje pliki z lokalnego klona z konfiguracją zainstalowaną. Nie pobiera zmian i nie modyfikuje plików.

Linux / WSL: `./install.sh --audit`

Windows PowerShell: `./install.ps1 -Audit`

Aby sprawdzić najnowszą wersję z GitHuba bez instalowania:

Linux / WSL:
```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

Windows PowerShell (bez uruchamiania drugiego pliku .ps1):
```powershell
$source = (Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1' -UseBasicParsing).Content
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Audit
```

## 5. Używanie w projektach

Po instalacji przejdź do katalogu dowolnego projektu i uruchom Claude Code:

```bash
cd ~/projekty/nazwa-projektu
claude
```

Skille są instalowane globalnie. Nie trzeba kopiować katalogu `.claude/skills` do repozytorium projektu.

## 6. Katalog konfiguracji

Domyślny katalog konfiguracji Claude Code to `~/.claude`.

Aby użyć innej lokalizacji, ustaw zmienną środowiskową `CLAUDE_CONFIG_DIR` przed uruchomieniem instalatora lub Claude Code.

## 7. Instalacja ze źródeł

### Linux / WSL

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh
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

Deinstalator usuwa wyłącznie skille wymienione w manifeście instalacyjnym oraz definicje agentów jawnie oznaczone jako zarządzane przez CGC. Przed usunięciem tworzy kopię zapasową i wymaga potwierdzenia. Zachowuje globalny plik `CLAUDE.md`, niezależne skille i lokalne definicje agentów.

## 9. Dostępne skille

- `cgc-design-system` – uniwersalny system projektowy, tokeny, wspólne komponenty, szablony, spójność UI oraz wzorce interfejsów zależne od ról i uprawnień;
- `cgc-backend` – standardy backendu PHP zgodne z wersją i architekturą projektu, endpointy HTTP/API, logika biznesowa, walidacja, uwierzytelnianie, autoryzacja i bezpieczeństwo;
- `cgc-frontend` – semantyczny HTML, JavaScript, istniejący framework interfejsu, CSS, dostępność, formularze i interakcje asynchroniczne;
- `cgc-database` – analiza baz SQL i problemów integralności danych, zapytania, indeksy, transakcje, migracje, blokady i współbieżność;
- `cgc-devops` – Linux, SSH, sieci, DNS, TLS, Docker, CI/CD, wdrożenia, monitoring, kopie zapasowe i niezawodność infrastruktury;
- `cgc-testing` – proporcjonalne testy jednostkowe, integracyjne, API, E2E i regresyjne bez niepotrzebnego rozbudowywania zestawu testów;
- `cgc-end-session` – zapis i aktualizacja `PROJECT_CONTEXT.md` oraz przygotowanie przekazania pracy;
- `cgc-start-session` – odczyt kontekstu, weryfikacja stanu projektu i wznowienie pracy;
- `cgc-environment-manager` – audyt środowiska, wersji i zależności;
- `cgc-test-runner` – rozpoznawanie i uruchamianie testów;
- `cgc-project-environment-provisioning` – analiza techniczna i kontrolowane przygotowanie środowisk projektowych.

## 10. Agenci specjalistyczni

Instalator kopiuje definicje subagentów z `.claude/agents/` do `~/.claude/agents/` (lub `CLAUDE_CONFIG_DIR/agents`). Dostępni agenci: `technical-advisor` (Opus), `code-reviewer` (Sonnet), `database-reviewer` (Sonnet), `security-reviewer` (Sonnet) i `performance-analyst` (Sonnet). Opisy i instrukcje agentów są po angielsku. Agenci specjalistyczni pre-loadują tylko przypisane im skille przez `skills:`; `technical-advisor` nie ma obowiązkowego preloadu. Główna sesja ma proaktywnie delegować pasujące zadania do najlepszego agenta, ale wybór agenta pozostaje heurystyczny i zależy od Claude Code. Narzędzia agentów są ograniczone do odczytu, a `permissionMode: plan` blokuje wykonywanie zmian. Pozostałe lokalne definicje agentów są zachowywane. Szczegóły i zasady routingu opisuje [MODEL_ROUTING.md](MODEL_ROUTING.md).

## 11. Dobór modeli

Domyślnie główna sesja korzysta z Opus. Haiku służy do rutynowych operacji, Sonnet do niezależnych przeglądów i analiz technicznych, a Opus do złożonych decyzji i doradztwa architektonicznego. Technical advisor powinien być uruchamiany na Opus. Pełna polityka: [MODEL_ROUTING.md](MODEL_ROUTING.md).

## 12. Zarządzanie kontekstem sesji

- `/cgc-end-session` aktualizuje `PROJECT_CONTEXT.md` w katalogu głównym projektu.
- `/cgc-start-session` odczytuje ten plik, sprawdza aktualny stan projektu i wraca do nierozpoczętych zadań.
- Wbudowane `/compact` kompresuje kontekst rozmowy w trakcie pracy; nie resetuje licznika zużycia tokenów ani limitu planu.
- `/clear` rozpoczyna nową rozmowę bez dotychczasowego kontekstu. Przed jego użyciem warto uruchomić `/cgc-end-session`.

## 13. Komendy operacyjne

Pełna lista i zasady używania znajdują się w [COMMANDS.md](COMMANDS.md). Dokument opisuje wzorce `SSH`, `STATUS`, `LOGS`, `TEST`, `PREVIEW`, `COMMIT PUSH`, `BACKUP`, `ROLLBACK` i `DEL`.

Komendy wskazują zamiar i środowisko, ale nie stanowią zgody na zmianę stanu systemu. Każda operacja modyfikująca wymaga osobnego, jednoznacznego zatwierdzenia.

## 14. Bezpieczeństwo i zakres operacji

Instalator i deinstalator prezentują plan działania i wymagają potwierdzenia przed modyfikacją plików. Deinstalator usuwa tylko skille z manifestu oraz agentów oznaczonych jako zarządzani przez CGC; zachowuje lokalne definicje.

Nie należy traktować instalacji skilli jako zgody na zmiany systemowe, operacje na bazach danych, modyfikacje usług ani wdrożenia aplikacji.
