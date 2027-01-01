# Claude Code – globalna konfiguracja i skille

Repozytorium zawiera globalne instrukcje i skille Claude Code.

**Status pakietu: finalny (stable).** Każdy skill ma metadane identyfikujące CGC, a `CGC-MANIFEST.json` opisuje pakiet i zarządzane komponenty. Skille są instalowane w katalogu konfiguracji użytkownika i dostępne we wszystkich projektach.

Skille obejmują backend, frontend, design system, bazy danych, DevOps i testowanie. Szczegółowy podział modeli Haiku/Sonnet/Opus opisuje [polityka doboru modeli](MODEL_ROUTING.md).

Dokumentacja jest dostępna w dwóch językach:
- [Dokumentacja angielska](README.en.md)
- [Instrukcja szczegółowa – PL](INSTRUKCJA.md)
- [Detailed instructions – EN](INSTRUKCJA.en.md)
- [Polityka doboru modeli Claude](MODEL_ROUTING.md)
- [Komendy operacyjne Claude Code](COMMANDS.md)

## Instalacja (Linux / WSL)

Wymagane są Bash, curl i tar. Instalacja nie wymaga Node.js, npm ani klonowania repozytorium.

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Aby pobrać konkretny tag lub commit zamiast bieżącego `main`, przekaż `--ref` instalatorowi:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --ref 'FULL_COMMIT_SHA'
```

Możesz też podać pełny SHA commita. Skrypt bootstrap nadal pobiera się z `main`; parametr wybiera wersję repozytorium instalowaną z archiwum.

Instalator pobiera aktualne repozytorium do katalogu tymczasowego, prezentuje plan zmian i wymaga potwierdzenia przed modyfikacją plików.

Podgląd planowanych zmian bez instalowania:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

## Instalacja (Windows PowerShell)

Wymagany jest Windows PowerShell 5.1 lub nowszy.

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

Aby zainstalować konkretny tag lub commit, pobierz skrypt bootstrap i przekaż parametr `-Ref`:

```powershell
$source = (irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1) -join "`n"
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Ref 'FULL_COMMIT_SHA'
```

Możesz też podać pełny SHA commita. Skrypt bootstrap nadal pobiera się z `main`; parametr wybiera wersję repozytorium instalowaną z archiwum.

Instalator pobiera aktualne repozytorium do katalogu tymczasowego, prezentuje plan zmian i wymaga potwierdzenia przed modyfikacją plików. Polecenie działa bez ręcznej zmiany `ExecutionPolicy`.

Podgląd planowanych zmian bez instalowania:

```powershell
$source = (irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1) -join "`n"
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Audit
```

## Aktualizacja

**Instalacja bez lokalnego klona (zalecana):** uruchom ponownie to samo polecenie co przy instalacji. Pobierze ono aktualną wersję repozytorium i zaktualizuje zarządzane skille.

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

**Instalacja z lokalnego klona:** najpierw zaktualizuj lokalne repozytorium, a następnie uruchom instalator.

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

**Audyt lokalnego klona:** pokazuje różnice między lokalnymi plikami a zainstalowaną konfiguracją. Nie pobiera zmian i nie modyfikuje plików.

Linux / WSL: `./install.sh --audit`

Windows PowerShell: `./install.ps1 -Audit`

Audyt lokalnego klona dotyczy wersji, która jest już pobrana w tym klonie. Aby sprawdzić najnowszą wersję z GitHuba bez instalowania, użyj zdalnego polecenia instalatora z parametrem audytu:

```powershell
$source = (irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1) -join "`n"
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Audit
```

## Używanie w innych projektach

Instalacja jest globalna. Nie trzeba kopiować katalogu skilli do poszczególnych repozytoriów.

```bash
cd ~/projekty/moj-projekt
claude
```

## Katalog konfiguracji

Domyślnie używany jest katalog `~/.claude`. Można go zmienić zmienną środowiskową `CLAUDE_CONFIG_DIR`.

## Instalacja ze źródeł

Alternatywnie można sklonować repozytorium i uruchomić instalator lokalnie.

Linux / WSL:

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh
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

Deinstalatory usuwają wyłącznie skille wymienione w manifeście instalacyjnym oraz definicje agentów jawnie oznaczone jako zarządzane przez CGC. Tworzą kopię zapasową i wymagają potwierdzenia. Zachowują `CLAUDE.md`, niezależne skille i lokalne definicje agentów.

## Dostępne skille

- `cgc-design-system` – uniwersalny system projektowy, tokeny, wspólne komponenty, szablony, spójność UI oraz wzorce interfejsów zależne od ról i uprawnień;
- `cgc-backend` – standardy backendu PHP zgodne z wersją i architekturą projektu, endpointy HTTP/API, logika biznesowa, walidacja, uwierzytelnianie, autoryzacja i bezpieczeństwo;
- `cgc-frontend` – semantyczny HTML, JavaScript, istniejący framework interfejsu, CSS, dostępność, formularze i interakcje asynchroniczne;
- `cgc-database` – analiza baz SQL i problemów integralności danych, zapytania, indeksy, transakcje, migracje, blokady i współbieżność;
- `cgc-devops` – Linux, SSH, sieci, DNS, TLS, Docker, CI/CD, wdrożenia, monitoring, kopie zapasowe i niezawodność infrastruktury;
- `cgc-testing` – proporcjonalna strategia testów jednostkowych, integracyjnych, API, E2E i regresyjnych, bez nadmiernego rozbudowywania testów;
- `cgc-end-session` – weryfikuje stan pracy, aktualizuje `PROJECT_CONTEXT.md`, porządkuje otwarte zadania i generuje prompt do wznowienia sesji;
- `cgc-start-session` – odczytuje `PROJECT_CONTEXT.md`, sprawdza aktualny stan projektu i wskazuje lub podejmuje kolejny bezpieczny krok;
- `cgc-environment-manager` – audyt środowiska, wersji runtime, bibliotek, pakietów i usług;
- `cgc-test-runner` – rozpoznawanie konfiguracji testów, dobieranie i uruchamianie testów;
- `cgc-project-environment-provisioning` – analiza techniczna i kontrolowane przygotowanie środowisk projektowych.

## Agenci specjalistyczni

Instalator udostępnia również subagentów Claude Code w `~/.claude/agents`: `technical-advisor` (Opus), `code-reviewer` (Sonnet), `database-reviewer` (Sonnet), `security-reviewer` (Sonnet) i `performance-analyst` (Sonnet). Agenci mają angielskie opisy i instrukcje, pre-loadują tylko skille potrzebne do swojej roli (z wyjątkiem lekkiego `technical-advisor`) oraz mają ograniczone narzędzia odczytu i tryb planowania. Główna sesja otrzymuje instrukcje proaktywnego delegowania zadań do najlepiej dopasowanego agenta; wybór pozostaje heurystyczny i zależy od Claude Code. Instalator aktualizuje pliki zarządzane przez pakiet, zachowując inne lokalne definicje agentów. Pełny opis: [MODEL_ROUTING.md](MODEL_ROUTING.md).

Domyślnie główna sesja korzysta z Opus. Haiku obsługuje rutynowe operacje, Sonnet niezależne przeglądy i analizy techniczne, a Opus złożone decyzje i doradztwo architektoniczne. Technical advisor powinien być uruchamiany na Opus. Szczegóły i zasady eskalacji: [MODEL_ROUTING.md](MODEL_ROUTING.md).

## Dostępne komendy operacyjne

Skróty komend są opisane w osobnym dokumencie: [COMMANDS.md](COMMANDS.md). Zawiera on wzorce `SSH`, `STATUS`, `LOGS`, `TEST`, `PREVIEW`, `COMMIT PUSH`, `BACKUP`, `ROLLBACK` i `DEL`, wraz z zasadami bezpieczeństwa i wymaganymi potwierdzeniami.

Komendy wskazują zamiar i środowisko, ale nie stanowią zgody na modyfikację. Każda operacja zmieniająca stan wymaga osobnego, jednoznacznego zatwierdzenia.

## Zarządzanie kontekstem Claude Code

- `/context` – pokazuje, co zajmuje okno kontekstu.
- `/compact` – kompresuje dotychczasową rozmowę. Możesz podać priorytet, np. `/compact zachowaj cel, decyzje architektoniczne, otwarte zadania i bieżący stan zmian; pomiń stare logi i powtórzenia`.
- Automatyczna kompresja – Claude Code może samodzielnie kompresować kontekst, gdy zbliża się do limitu.
- Subagenci – zlecaj im niezależne, duże analizy lub przegląd wielu plików; do głównej sesji wraca podsumowanie zamiast całego przebiegu pracy.
- `/clear` – rozpoczyna nową rozmowę. Wcześniej zapisz stan przez `/cgc-end-session`, jeśli chcesz zachować ciągłość pracy.

Kompresja nie resetuje zużycia tokenów ani limitu planu.

## Model instalacji

Instalator prowadzi listę zainstalowanych skilli w `~/.claude/.claude-global-config-managed-skills`. Metadane `owner: CGC` i `package: claude-global-config` w każdym `SKILL.md` identyfikują pochodzenie skilla, a `CGC-MANIFEST.json` opisuje pakiet źródłowy. Wszystkie skille pakietu używają prefiksu `cgc-`, aby uniknąć kolizji nazw z lokalnymi skillami i innymi pakietami. Skille spoza manifestu instalacyjnego pozostają nietknięte.
