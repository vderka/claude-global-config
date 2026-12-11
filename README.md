# Claude Code - globalna konfiguracja i skille

Repozytorium zawiera globalne instrukcje i skille Claude Code. Skille instalowane sa w katalogu konfiguracji użytkownika i sa dostępne we wszystkich projektach.

Skille obejmują backend, frontend, design system, bazy danych, DevOps i testowanie. Szczegółowy podział modeli Haiku/Sonnet/Opus opisuje [polityka doboru modeli](MODEL_ROUTING.md).

Dokumentacja jest dostepna w dwoch jezykach:
- [English documentation](README.en.md)
- [Instrukcja szczegolowa - PL](Instrukcja.md)
- [Detailed instructions - EN](Instrukcja.en.md)
- [Polityka doboru modeli Claude](MODEL_ROUTING.md)

## Instalacja (Linux / WSL)

Wymagane sa Bash, curl i tar. Instalacja nie wymaga Node.js, npm ani klonowania repozytorium.

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Instalator pobiera aktualne repozytorium do katalogu tymczasowego, prezentuje plan zmian i wymaga potwierdzenia przed modyfikacja plików.

Podglad planowanych zmian bez instalowania:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

## Instalacja (Windows PowerShell)

Wymagany jest Windows PowerShell 5.1 lub nowszy.

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

Instalator pobiera aktualne repozytorium do katalogu tymczasowego, prezentuje plan zmian i wymaga potwierdzenia przed modyfikacja plików.

Podglad planowanych zmian bez instalowania:

```powershell
$script = Join-Path $env:TEMP 'claude-global-config-install.ps1'
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1' -OutFile $script
& $script -Audit
```

## Aktualizacja

**Instalacja bez lokalnego klona (zalecane):** uruchom ponownie to samo polecenie co przy instalacji. Pobierze ono aktualna wersję repozytorium i zaktualizuje zarządzane skille.

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

**Instalacja z lokalnego klona:** jeśli repozytorium zostało wczesniej sklonowane, uzyj dedykowanego aktualizatora. Sprawdzi on gałąź `main` i czystosc katalogu roboczego, pobierze zmiany przez fast-forward, a nastepnie uruchomi instalator.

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

**Audyt lokalnego klona:** pokazuje roznice między lokalnymi plikami a zainstalowana konfiguracja. Nie wykonuje `git pull` ani nie zmienia plików.

Linux / WSL: `./update.sh --audit`

Windows PowerShell: `./update.ps1 -Audit`

Audyt lokalnego klona dotyczy wersji, ktora jest juz pobrana w tym klonie. Aby sprawdzic najnowsza wersję z GitHuba bez instalowania, uzyj zdalnego polecenia instalatora z parametrem audytu:

```powershell
$script = Join-Path $env:TEMP 'claude-global-config-install.ps1'
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1' -OutFile $script
& $script -Audit
```

## Uzywanie w innych projektach

Instalacja jest globalna. Nie trzeba kopiowac katalogu skilli do poszczegolnych repozytoriow.

```bash
cd ~/projekty/moj-projekt
claude
```

## Katalog konfiguracji

Domyślnie używany jest katalog `~/.claude`. Można go zmienić zmienną środowiskową `CLAUDE_CONFIG_DIR`.

## Instalacja ze zrodel

Alternatywnie można sklonowac repozytorium i uruchomić instalator lokalnie.

Linux / WSL:

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh update.sh
./install.sh --audit
./install.sh
```

Windows PowerShell:

```powershell
git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
Set-Location "$HOME\claude-global-config"
.\install.ps1 -Audit
.\install.ps1
```

## Deinstalacja

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.ps1 | iex
```

Deinstalatory usuwają wyłącznie skille wymienione w manifeście tego pakietu, tworzą kopie zapasową i wymagają potwierdzenia. Nie usuwają `CLAUDE.md` ani skilli spoza manifestu.

## Dostępne skille

- `design-system` - uniwersalny system projektowy, tokeny, wspólne komponenty, szablony, spójność UI oraz wzorce interfejsow zależne od rol i uprawnień;
- `backend` - standardy PHP 8+, endpointow HTTP/API, logiki biznesowej, walidacji, uwierzytelniania, autoryzacji i bezpieczeństwa backendu;
- `frontend` - standardy HTML, vanilla JavaScript, najnowszego stabilnego Bootstrap, CSS, dostępności, formularzy i interakcji asynchronicznych;
- `database` - standardy MariaDB, MySQL, Microsoft SQL Server i PDO, bezpieczeństwa SQL, transakcji, migracji, indeksow i wydajności;
- `devops` - Linux, SSH, sieci, DNS, TLS, Docker, CI/CD, wdrożenia, monitoring, kopie zapasowe i niezawodnosc infrastruktury;
- `testing` - proporcjonalna strategia testów jednostkowych, integracyjnych, API, E2E i regresyjnych, bez nadmiernego rozbudowywania testów;
- `end-session` - weryfikuje stan pracy, aktualizuje `PROJECT_CONTEXT.md`, porzadkuje otwarte zadania i generuje prompt do wznowienia sesji;
- `start-session` - odczytuje `PROJECT_CONTEXT.md`, sprawdza aktualny stan projektu i wskazuje lub podejmuje kolejny bezpieczny krok;
- `environment-manager` - audyt środowiska, wersji runtime, bibliotek, pakietow i usług;
- `test-runner` - rozpoznawanie konfiguracji testów, dobieranie i uruchamianie testów;
- `project-environment-provisioning` - analiza techniczna i kontrolowane przygotowanie środowisk projektowych.

## Agenci specjalistyczni

Instalator udostepnia rowniez subagentow Claude Code w `~/.claude/agents`: `technical-advisor` (Opus), `code-reviewer` (Sonnet), `database-reviewer` (Sonnet), `security-reviewer` (Sonnet) i `performance-analyst` (Sonnet). Agenci maja angielskie opisy i instrukcje, pre-loaduja tylko skille potrzebne do swojej roli (z wyjątkiem lekkiego `technical-advisor`) oraz maja ograniczone narzędzia odczytu i tryb planowania. Główna sesja otrzymuje instrukcje proaktywnego delegowania zadań do najlepiej dopasowanego agenta; wybór pozostaje heurystyczny i zależy od Claude Code. Instalator aktualizuje pliki zarządzane przez pakiet, zachowując inne lokalne definicje agentow. Pelny opis: [MODEL_ROUTING.md](MODEL_ROUTING.md).



Domyślnie główna sesja korzysta z Opus. Haiku obsluguje rutynowe operacje, Sonnet niezależne przeglądy i analizy techniczne, a Opus złożone decyzje i doradztwo architektoniczne. Technical advisor powinien byc uruchamiany na Opus. Szczegoly i zasady eskalacji: [MODEL_ROUTING.md](MODEL_ROUTING.md).

## Zarządzanie kontekstem Claude Code

- `/context` - pokazuje, co zajmuje okno kontekstu.
- `/compact` - kompresuje dotychczasową rozmowe. Mozesz podac priorytet, np. `/compact zachowaj cel, decyzje architektoniczne, otwarte zadania i biezacy stan zmian; pomin stare logi i powtórzenia`.
- Automatyczna kompresja - Claude Code moze samodzielnie kompresowac kontekst, gdy zbliza sie do limitu.
- Subagenci - zlecaj im niezależne, duże analizy lub przegląd wielu plików; do glownej sesji wraca podsumowanie zamiast calego przebiegu pracy.
- `/clear` - rozpoczyna nową rozmowe. Wczesniej zapisz stan przez `/end-session`, jeśli chcesz zachować ciaglosc pracy.

Kompresja nie resetuje zuzycia tokenów ani limitu planu.

## Model instalacji

Instalator zarzadza manifestem skilli, prezentuje plan operacji, wykonuje kopie zapasowe i wykorzystuje etap staging. Skille spoza manifestu pozostaja nietkniete.
