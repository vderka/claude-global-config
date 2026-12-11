# Polityka doboru modeli Claude Code

Ten dokument opisuje domyslny podzial pracy miedzy modele. Celem jest zachowanie wysokiej jakosci decyzji technicznych przy ograniczeniu kosztu i niepotrzebnego delegowania.

## Domyslny podzial

| Model | Typ zadan | Przyklady |
|---|---|---|
| **Haiku** | Rutynowe, mechaniczne i dobrze zdefiniowane | Odczyt/listowanie plikow, proste polecenia Bash, status i podstawowe operacje Git, wyszukiwanie nazw i referencji |
| **Sonnet** | Analiza techniczna o sredniej lub wysokiej zlozonosci | Code review, analiza bezpieczenstwa, przeglad SQL, analiza wydajnosci, testow, integracji, diagnostyka typowych bledow |
| **Opus** | Zlozone rozumowanie, projektowanie i decyzje o duzym wplywie | Architektura systemu, planowanie implementacji, refaktoryzacja, trudne debugowanie, zlozone problemy wspolbieznosci, ryzykowne zmiany i decyzje techniczne |

## Glowna sesja
- Domyslnie glowna sesja Claude Code powinna pracowac na **Opus**.
- To jest polityka i zalecenie dla sposobu pracy, a nie automatyczna zmiana modelu przez plik CLAUDE.md. Model sesji ustaw w Claude Code poleceniem /model opus albo w konfiguracji uzytkownika; ustawienia CLI, srodowiska lub organizacji moga miec wlasne pierwszenstwo.
- Glowna sesja zachowuje odpowiedzialnosc za zrozumienie celu, plan, koordynacje pracy, integracje wynikow subagentow i koncowa weryfikacje.
- Zadania rutynowe mozna delegowac do Haiku, a niezalezne przeglady i analizy do Sonnet.
- Nie deleguj prostych czynnosci bez realnej korzysci. Subagent ma ograniczac koszt/kontekst lub dostarczyc niezalezna ekspertyze, a nie mnozyc liczbe krokow.

## Technical advisor - Opus
Dla trudnych decyzji lub potrzeby niezaleznej, krytycznej opinii uruchom subagenta w roli **technical advisor** i jawnie wybierz **Opus** (model: opus).

Advisor powinien:
- niezaleznie przeanalizowac wymagania i zalozenia;
- ocenic architekture oraz istotne alternatywy;
- wskazac kompromisy, ryzyka, zaleznosci, koszty utrzymania i konsekwencje wydajnosciowe;
- zweryfikowac kwestie bezpieczenstwa, spojnosci danych, kompatybilnosci i skalowalnosci;
- zakwestionowac rozwiazanie glownej sesji, jesli widzi lepsza lub bezpieczniejsza droge;
- przedstawic rekomendacje, uzasadnienie i poziom pewnosci.

Advisor domyslnie jest konsultantem read-only: analizuje i rekomenduje, ale nie modyfikuje plikow, nie wykonuje migracji, nie wdraza i nie zmienia stanu systemu. Implementacja wymaga osobnego polecenia uzytkownika.

## Kiedy eskalowac do Opus
- Decyzja zmienia granice modulow, kontrakty API lub architekture.
- Zmiana obejmuje wiele warstw albo ma duzy wplyw na kompatybilnosc.
- Diagnoza jest trudna, niejednoznaczna lub wymaga polaczenia wielu zrodel.
- Dotyczy krytycznego bezpieczenstwa, wspolbieznosci, integralnosci danych albo produkcyjnej bazy.
- Rozwiazanie moze istotnie zmienic wydajnosc, skalowalnosc lub koszty utrzymania.
- Sonnet nie rozwiazal problemu lub przedstawione warianty maja istotne konsekwencje.

Nie eskaluj kazdego zadania. Rutynowe poprawki, proste CRUD, formatowanie, odczyt plikow i standardowe operacje nie wymagaja automatycznie Opusa.

## Zasady delegowania
- Git/file/Bash operator: Haiku, jesli zadanie jest rutynowe i ma jasno okreslony zakres.
- Code reviewer: Sonnet; Opus tylko dla zmian architektonicznych lub krytycznych.
- Database / security / performance review: Sonnet jako pierwszy poziom; Opus dla zlozonych lub wysokiego ryzyka przypadkow.
- Technical advisor: Opus.
- Subagent otrzymuje konkretny cel, zakres, ograniczenia i oczekiwany format wyniku.
- Subagent nie moze omijac zasad zgody, bezpieczenstwa, dostepu ani ograniczen operacyjnych z globalnego CLAUDE.md.

## Konfiguracja i dostepnosc
- W definicji subagenta model wybiera sie przez pole frontmatter: model: haiku, model: sonnet, model: opus albo model: inherit.
- Przy pojedynczym wywolaniu model moze byc rowniez wskazany jawnie przez parametr delegowania, jesli dana wersja Claude Code to obsluguje.
- Jawny model wywolania moze miec pierwszenstwo przed modelem z definicji subagenta. Konfiguracja organizacji, dostepne modele i zmienne srodowiskowe moga ograniczac wybor.
- Alias modelu nie przypina konkretnej wersji. Claude Code rozwiazuje alias do aktualnie dostepnego modelu z danej rodziny.
- Nie wpisuj na stale numerow wersji modeli w globalnej polityce. Weryfikuj aktualne mozliwosci w dokumentacji Claude Code i ustawieniach konta.

## Agenci projektowi i routing funkcjonalny

Repozytorium zawiera gotowe definicje subagentow w `.claude/agents/`. Instalator kopiuje je do `~/.claude/agents/` (albo do katalogu wskazanego przez `CLAUDE_CONFIG_DIR`), zachowujac pozostale lokalne definicje agentow.

| Obszar / potrzeba | Agent | Model | Preloaded skills | Kiedy uruchamiac |
|---|---|---|---|---|
| Architektura i niezalezna opinia | `technical-advisor` | Opus | None by default | Decyzje wielowarstwowe, istotne ryzyko, trudny problem, druga opinia |
| Code review | `code-reviewer` | Sonnet | `testing`, `backend`, `frontend` | Po istotnej implementacji, przed scaleniem lub przy diagnozie regresji |
| Baza danych | `database-reviewer` | Sonnet | `database`, `backend`, `testing` | SQL, indeksy, transakcje, migracje, wspolbieznosc i integralnosc |
| Bezpieczenstwo | `security-reviewer` | Sonnet | `backend`, `database`, `devops` | Uwierzytelnianie, autoryzacja, dane, API, integracje i powierzchnia ataku |
| Wydajnosc | `performance-analyst` | Sonnet | `backend`, `frontend`, `database`, `devops` | Spowolnienia, kosztowne zapytania, API, renderowanie i zuzycie zasobow |

### Powiazanie agentow ze skillami

- Agenci wyspecjalizowani pre-loaduja tylko skille potrzebne do swojej roli przez pole `skills:` w YAML frontmatter.
- `description` sluzy do wyboru i automatycznego routingu agenta; `skills:` dolacza instrukcje domenowe do kontekstu agenta po jego uruchomieniu. Te pola pelnia rozne funkcje.
- `technical-advisor` celowo nie pre-loaduje skilli, aby zachowac neutralny, lekki kontekst. Moze analizowac dostepne materialy i prosic glowna sesje o brakujace informacje.
- Nie dodawaj agentowi wszystkich skilli. Nadmierny preload zwieksza zuzycie kontekstu i tokenow, a nie gwarantuje lepszej analizy.
- Nazwy w `skills:` musza odpowiadac katalogom skilli dostepnym w globalnej konfiguracji.

### Granice agentow

Wszyscy powyzsi agenci maja ograniczony zestaw narzedzi `Read, Grep, Glob` oraz `permissionMode: plan`. Nie dostaja narzedzi zapisu ani Bash. Ich zadaniem jest analiza i rekomendacja, nie implementacja. To techniczne ograniczenie narzedzi, a nie tylko deklaracja w promptach.

Nie ma osobnego stalego agenta Haiku. Rutynowe operacje wykonuj bez delegowania, gdy to najtansze, albo deleguj do lekkiego agenta tylko wtedy, gdy dana konfiguracja i zadanie rzeczywiscie na tym zyskuja. Haiku pozostaje wyborem dla prostych zadan delegowanych, ale nie jest automatycznie wymuszany przez plik CLAUDE.md.

### Reguly automatycznego wyboru i delegowania

- Glowna sesja powinna rozpoznawac obszar zadania i proaktywnie delegowac niezalezna analize do agenta, ktorego `description` najlepiej pasuje do problemu. Uzytkownik nie musi podawac nazwy agenta.
- Backend/frontend i istotne zmiany kodu: glowna sesja implementuje; `code-reviewer` wykonuje niezalezny przeglad po implementacji lub przed scaleniem.
- SQL, schematy, migracje i spojność danych: `database-reviewer`; eskalacja do Opus przy zmianie architektury danych, wysokim ryzyku lub zlozonej wspolbieznosci.
- Uwierzytelnianie, autoryzacja, dane wrazliwe i powierzchnia ataku: `security-reviewer`. Nie uruchamiaj go do kazdej zmiany kodu, tylko gdy zakres dotyka granic bezpieczenstwa.
- Spowolnienia i zmiany o istotnym wplywie na zasoby: `performance-analyst`; wymagaj metryk/profilowania, gdy wniosek ma stwierdzac rzeczywista poprawe.
- Architektura, integracje wielosystemowe i decyzje o duzym wplywie: glowna sesja Opus; `technical-advisor` jako niezalezna kontrola, gdy druga opinia zmniejsza istotne ryzyko.
- DevOps: typowa diagnostyka moze byc analizowana przez glowna sesje lub odpowiedniego agenta; `technical-advisor`/Opus dla zmian infrastruktury o duzym promieniu oddzialywania.
- Wybierz jednego agenta jako domyslnego recenzenta. Dodaj drugiego tylko wtedy, gdy sprawdza inny, niezalezny wymiar ryzyka. Nigdy nie uruchamiaj wszystkich agentow rutynowo.
- Po otrzymaniu wynikow glowna sesja ma je krytycznie zweryfikowac, rozstrzygnac rozbieznosci i podsumowac. Delegowanie nie przenosi odpowiedzialnosci za koncowy wynik.

### Uruchamianie i weryfikacja

Subagenci sa dostepni globalnie po instalacji. W Claude Code wybieraj ich po nazwie (np. `technical-advisor`, `database-reviewer`) albo popros glowna sesje o delegowanie do konkretnego typu. Definicje sa ladowane przez Claude Code jako subagenci; po instalacji uruchom ponownie sesje, jesli nowi agenci nie pojawiaja sie na liscie.

Model z frontmatter jest modelem docelowym agenta. Rzeczywisty model i dostepnosc zalezy od wersji Claude Code, konta i polityk organizacji; weryfikuj faktyczne wykonanie w interfejsie sesji lub `/tasks`. Nie raportuj delegowania, jesli nie zostalo wykonane.

## Dokumentacja Claude Code
- [Custom subagents - model selection and configuration](https://code.claude.com/docs/en/sub-agents)
- [Settings and model selection](https://code.claude.com/docs/en/settings)

## Kontrola wykonania
- W trakcie pracy sprawdzaj rzeczywisty model subagenta w widoku /tasks, jesli jest dostepny w uzywanej wersji Claude Code.
- Nie zakladaj, ze model zostal zmieniony tylko dlatego, ze polecenie o tym wspomnialo.
- Raportuj delegowanie tylko wtedy, gdy rzeczywiscie zostalo wykonane.

## Zasada nadrzedna
Dobieraj najmniejszy model, ktory wiarygodnie wykona dane zadanie. Zachowuj Opus dla rozumowania, architektury i decyzji o wysokiej stawce; korzystaj z Sonnet do solidnej analizy i Haiku do prostych, powtarzalnych operacji.
