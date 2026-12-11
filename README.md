# Claude Code - globalna konfiguracja i skille

Repozytorium zawiera globalne instrukcje i skille Claude Code. Skille instalowane sa w katalogu konfiguracji uzytkownika i sa dostepne we wszystkich projektach.

Skille obejmuja backend, frontend, design system, bazy danych, DevOps i testowanie. Szczegolowy podzial modeli Haiku/Sonnet/Opus opisuje [polityka doboru modeli](MODEL_ROUTING.md).

Dokumentacja jest dostepna w dwoch jezykach:
- [English documentation](README.en.md)
- [Instrukcja szczegolowa - PL](INSTRUKCJA.md)
- [Detailed instructions - EN](INSTRUKCJA.en.md)
- [Polityka doboru modeli Claude](MODEL_ROUTING.md)

## Instalacja (Linux / WSL)

Wymagane sa Bash, curl i tar. Instalacja nie wymaga Node.js, npm ani klonowania repozytorium.

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Instalator pobiera aktualne repozytorium do katalogu tymczasowego, prezentuje plan zmian i wymaga potwierdzenia przed modyfikacja plikow.

Podglad planowanych zmian bez instalowania:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

## Instalacja (Windows PowerShell)

Wymagany jest Windows PowerShell 5.1 lub nowszy.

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

## Aktualizacja

**Instalacja bez lokalnego klona (zalecane):** uruchom ponownie to samo polecenie co przy instalacji. Pobierze ono aktualna wersje repozytorium i zaktualizuje zarzadzane skille.

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

**Instalacja z lokalnego klona:** jesli repozytorium zostalo wczesniej sklonowane, uzyj dedykowanego aktualizatora. Sprawdzi on galaz `main` i czystosc katalogu roboczego, pobierze zmiany przez fast-forward, a nastepnie uruchomi instalator.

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

**Audyt lokalnego klona:** pokazuje roznice miedzy lokalnymi plikami a zainstalowana konfiguracja. Nie wykonuje `git pull` ani nie zmienia plikow.

Linux / WSL: `./update.sh --audit`

Windows PowerShell: `./update.ps1 -Audit`

Audyt lokalnego klona dotyczy wersji, ktora jest juz pobrana w tym klonie. Aby sprawdzic najnowsza wersje z GitHuba bez instalowania, uzyj zdalnego polecenia instalatora z parametrem audytu:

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

Domyslnie uzywany jest katalog `~/.claude`. Mozna go zmienic zmienna srodowiskowa `CLAUDE_CONFIG_DIR`.

## Instalacja ze zrodel

Alternatywnie mozna sklonowac repozytorium i uruchomic instalator lokalnie.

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

Deinstalatory usuwaja wylacznie skille wymienione w manifeście tego pakietu, tworza kopie zapasowa i wymagaja potwierdzenia. Nie usuwaja `CLAUDE.md` ani skilli spoza manifestu.

## Dostepne skille

- `design-system` - uniwersalny system projektowy, tokeny, wspolne komponenty, szablony, spojnosc UI oraz wzorce interfejsow zalezne od rol i uprawnien;
- `backend` - standardy PHP 8+, endpointow HTTP/API, logiki biznesowej, walidacji, uwierzytelniania, autoryzacji i bezpieczenstwa backendu;
- `frontend` - standardy HTML, vanilla JavaScript, najnowszego stabilnego Bootstrap, CSS, dostepnosci, formularzy i interakcji asynchronicznych;
- `database` - standardy MariaDB, MySQL, Microsoft SQL Server i PDO, bezpieczenstwa SQL, transakcji, migracji, indeksow i wydajnosci;
- `devops` - Linux, SSH, sieci, DNS, TLS, Docker, CI/CD, wdrozenia, monitoring, kopie zapasowe i niezawodnosc infrastruktury;
- `testing` - proporcjonalna strategia testow jednostkowych, integracyjnych, API, E2E i regresyjnych, bez nadmiernego rozbudowywania testow;
- `end-session` - weryfikuje stan pracy, aktualizuje `PROJECT_CONTEXT.md`, porzadkuje otwarte zadania i generuje prompt do wznowienia sesji;
- `start-session` - odczytuje `PROJECT_CONTEXT.md`, sprawdza aktualny stan projektu i wskazuje lub podejmuje kolejny bezpieczny krok;
- `environment-manager` - audyt srodowiska, wersji runtime, bibliotek, pakietow i uslug;
- `test-runner` - rozpoznawanie konfiguracji testow, dobieranie i uruchamianie testow;
- `project-environment-provisioning` - analiza techniczna i kontrolowane przygotowanie srodowisk projektowych.

## Agenci specjalistyczni

Instalator udostepnia rowniez subagentow Claude Code w `~/.claude/agents`: `technical-advisor` (Opus), `code-reviewer` (Sonnet), `database-reviewer` (Sonnet), `security-reviewer` (Sonnet) i `performance-analyst` (Sonnet). Agenci maja angielskie opisy i instrukcje, pre-loaduja tylko skille potrzebne do swojej roli (z wyjatkiem lekkiego `technical-advisor`) oraz maja ograniczone narzedzia odczytu i tryb planowania. Glowna sesja otrzymuje instrukcje proaktywnego delegowania zadan do najlepiej dopasowanego agenta; wybor pozostaje heurystyczny i zalezy od Claude Code. Instalator aktualizuje pliki zarzadzane przez pakiet, zachowujac inne lokalne definicje agentow. Pelny opis: [MODEL_ROUTING.md](MODEL_ROUTING.md).



Domyslnie glowna sesja korzysta z Opus. Haiku obsluguje rutynowe operacje, Sonnet niezalezne przeglady i analizy techniczne, a Opus zlozone decyzje i doradztwo architektoniczne. Technical advisor powinien byc uruchamiany na Opus. Szczegoly i zasady eskalacji: [MODEL_ROUTING.md](MODEL_ROUTING.md).

## Zarzadzanie kontekstem Claude Code

- `/context` - pokazuje, co zajmuje okno kontekstu.
- `/compact` - kompresuje dotychczasowa rozmowe. Mozesz podac priorytet, np. `/compact zachowaj cel, decyzje architektoniczne, otwarte zadania i biezacy stan zmian; pomin stare logi i powtorzenia`.
- Automatyczna kompresja - Claude Code moze samodzielnie kompresowac kontekst, gdy zbliza sie do limitu.
- Subagenci - zlecaj im niezalezne, duze analizy lub przeglad wielu plikow; do glownej sesji wraca podsumowanie zamiast calego przebiegu pracy.
- `/clear` - rozpoczyna nowa rozmowe. Wczesniej zapisz stan przez `/end-session`, jesli chcesz zachowac ciaglosc pracy.

Kompresja nie resetuje zuzycia tokenow ani limitu planu.

## Model instalacji

Instalator zarzadza manifestem skilli, prezentuje plan operacji, wykonuje kopie zapasowe i wykorzystuje etap staging. Skille spoza manifestu pozostaja nietkniete.
