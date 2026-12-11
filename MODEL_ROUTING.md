# Polityka doboru modeli Claude Code

Ten dokument opisuje domyślny podział pracy między modele. Celem jest zachowanie wysokiej jakości decyzji technicznych przy ograniczeniu kosztu i niepotrzebnego delegowania.

## Domyślny podział

| Model | Typ zadań | Przyklady |
|---|---|---|
| **Haiku** | Rutynowe, mechaniczne i dobrze zdefiniowane | Odczyt/listowanie plików, proste polecenia Bash, status i podstawowe operacje Git, wyszukiwanie nazw i referencji |
| **Sonnet** | Analiza techniczna o średniej lub wysokiej złożoności | Code review, analiza bezpieczeństwa, przegląd SQL, analiza wydajności, testów, integracji, diagnostyka typowych błędów |
| **Opus** | Złożone rozumowanie, projektowanie i decyzje o duzym wpływie | Architektura systemu, planowanie implementacji, refaktoryzacja, trudne debugowanie, złożone problemy współbieżności, ryzykowne zmiany i decyzje techniczne |

## Główna sesja
- Domyślnie główna sesja Claude Code powinna pracować na **Opus**.
- To jest polityka i zalecenie dla sposobu pracy, a nie automatyczna zmiana modelu przez plik CLAUDE.md. Model sesji ustaw w Claude Code poleceniem /model opus albo w konfiguracji użytkownika; ustawienia CLI, środowiska lub organizacji mogą mieć wlasne pierwszeństwo.
- Główna sesja zachowuje odpowiedzialność za zrozumienie celu, plan, koordynację pracy, integrację wyników subagentow i końcową weryfikację.
- Zadania rutynowe można delegować do Haiku, a niezależne przeglądy i analizy do Sonnet.
- Nie deleguj prostych czynności bez realnej korzyści. Subagent ma ograniczac koszt/kontekst lub dostarczyc niezależną ekspertyze, a nie mnozyc liczbę krokow.

## Technical advisor - Opus
Dla trudnych decyzji lub potrzeby niezależnej, krytycznej opinii uruchom subagenta w roli **technical advisor** i jawnie wybierz **Opus** (model: opus).

Advisor powinien:
- niezależnie przeanalizowac wymagania i zalozenia;
- ocenic architekture oraz istotne alternatywy;
- wskazac kompromisy, ryzyka, zależności, koszty utrzymania i konsekwencje wydajnosciowe;
- zweryfikować kwestie bezpieczeństwa, spójności danych, kompatybilności i skalowalnosci;
- zakwestionowac rozwiązanie glownej sesji, jeśli widzi lepsza lub bezpieczniejsza droge;
- przedstawic rekomendacje, uzasadnienie i poziom pewnosci.

Advisor domyślnie jest konsultantem read-only: analizuje i rekomenduje, ale nie modyfikuje plików, nie wykonuje migracji, nie wdraza i nie zmienia stanu systemu. Implementacja wymaga osobnego polecenia użytkownika.

## Kiedy eskalowac do Opus
- Decyzja zmienia granice modułów, kontrakty API lub architekture.
- Zmiana obejmuje wiele warstw albo ma duzy wpływ na kompatybilność.
- Diagnoza jest trudna, niejednoznaczna lub wymaga polaczenia wielu zrodel.
- Dotyczy krytycznego bezpieczeństwa, współbieżności, integralnosci danych albo produkcyjnej bazy.
- Rozwiązanie moze istotnie zmienić wydajność, skalowalnosc lub koszty utrzymania.
- Sonnet nie rozwiazal problemu lub przedstawione warianty maja istotne konsekwencje.

Nie eskaluj kazdego zadania. Rutynowe poprawki, proste CRUD, formatowanie, odczyt plików i standardowe operacje nie wymagają automatycznie Opusa.

## Zasady delegowania
- Git/file/Bash operator: Haiku, jeśli zadanie jest rutynowe i ma jasno okreslony zakres.
- Code reviewer: Sonnet; Opus tylko dla zmian architektonicznych lub krytycznych.
- Database / security / performance review: Sonnet jako pierwszy poziom; Opus dla zlozonych lub wysokiego ryzyka przypadków.
- Technical advisor: Opus.
- Subagent otrzymuje konkretny cel, zakres, ograniczenia i oczekiwany format wyniku.
- Subagent nie moze omijac zasad zgody, bezpieczeństwa, dostepu ani ograniczen operacyjnych z globalnego CLAUDE.md.

## Konfiguracja i dostepnosc
- W definicji subagenta model wybiera sie przez pole frontmatter: model: haiku, model: sonnet, model: opus albo model: inherit.
- Przy pojedynczym wywołaniu model moze byc rowniez wskazany jawnie przez parametr delegowania, jeśli dana wersja Claude Code to obsluguje.
- Jawny model wywołania moze mieć pierwszeństwo przed modelem z definicji subagenta. Konfiguracja organizacji, dostępne modele i zmienne srodowiskowe mogą ograniczac wybór.
- Alias modelu nie przypina konkretnej wersji. Claude Code rozwiazuje alias do aktualnie dostepnego modelu z danej rodziny.
- Nie wpisuj na stale numerow wersji modeli w globalnej polityce. Weryfikuj aktualne możliwości w dokumentacji Claude Code i ustawieniach konta.

## Agenci projektowi i routing funkcjonalny

Repozytorium zawiera gotowe definicje subagentow w `.claude/agents/`. Instalator kopiuje je do `~/.claude/agents/` (albo do katalogu wskazanego przez `CLAUDE_CONFIG_DIR`), zachowując pozostałe lokalne definicje agentow.

| Obszar / potrzeba | Agent | Model | Preloaded skills | Kiedy uruchamiać |
|---|---|---|---|---|
| Architektura i niezależną opinia | `technical-advisor` | Opus | None by default | Decyzje wielowarstwowe, istotne ryzyko, trudny problem, druga opinia |
| Code review | `code-reviewer` | Sonnet | `testing`, `backend`, `frontend` | Po istotnej implementacji, przed scaleniem lub przy diagnozie regresji |
| Baza danych | `database-reviewer` | Sonnet | `database`, `backend`, `testing` | SQL, indeksy, transakcje, migracje, wspolbieznosc i integralnosc |
| Bezpieczeństwo | `security-reviewer` | Sonnet | `backend`, `database`, `devops` | Uwierzytelnianie, autoryzacja, dane, API, integrację i powierzchnia ataku |
| Wydajność | `performance-analyst` | Sonnet | `backend`, `frontend`, `database`, `devops` | Spowolnienia, kosztowne zapytania, API, renderowanie i zuzycie zasobów |

### Powiązanie agentow ze skillami

- Agenci wyspecjalizowani pre-loaduja tylko skille potrzebne do swojej roli przez pole `skills:` w YAML frontmatter.
- `description` sluzy do wyboru i automatycznego routingu agenta; `skills:` dolacza instrukcje domenowe do kontekstu agenta po jego uruchomieniu. Te pola pelnia rozne funkcje.
- `technical-advisor` celowo nie pre-loaduje skilli, aby zachować neutralny, lekki kontekst. Moze analizowac dostępne materialy i prosic główna sesje o brakujace informacje.
- Nie dodawaj agentowi wszystkich skilli. Nadmierny preload zwieksza zuzycie kontekstu i tokenów, a nie gwarantuje lepszej analizy.
- Nazwy w `skills:` musza odpowiadac katalogom skilli dostepnym w globalnej konfiguracji.

### Granice agentow

Wszyscy powyzsi agenci maja ograniczony zestaw narzędzi `Read, Grep, Glob` oraz `permissionMode: plan`. Nie dostaja narzędzi zapisu ani Bash. Ich zadaniem jest analiza i rekomendacja, nie implementacja. To techniczne ograniczenie narzędzi, a nie tylko deklaracja w promptach.

Nie ma osobnego stalego agenta Haiku. Rutynowe operacje wykonuj bez delegowania, gdy to najtansze, albo deleguj do lekkiego agenta tylko wtedy, gdy dana konfiguracja i zadanie rzeczywiście na tym zyskuja. Haiku pozostaje wyborem dla prostych zadań delegowanych, ale nie jest automatycznie wymuszany przez plik CLAUDE.md.

### Reguły automatycznego wyboru i delegowania

- Główna sesja powinna rozpoznawac obszar zadania i proaktywnie delegować niezależną analizę do agenta, ktorego `description` najlepiej pasuje do problemu. Uzytkownik nie musi podawac nazwy agenta.
- Backend/frontend i istotne zmiany kodu: główna sesja implementuje; `code-reviewer` wykonuje niezalezny przegląd po implementacji lub przed scaleniem.
- SQL, schematy, migracje i spojność danych: `database-reviewer`; eskalacja do Opus przy zmianie architektury danych, wysokim ryzyku lub zlozonej współbieżności.
- Uwierzytelnianie, autoryzacja, dane wrazliwe i powierzchnia ataku: `security-reviewer`. Nie uruchamiaj go do kazdej zmiany kodu, tylko gdy zakres dotyka granic bezpieczeństwa.
- Spowolnienia i zmiany o istotnym wpływie na zasoby: `performance-analyst`; wymagaj metryk/profilowania, gdy wniosek ma stwierdzac rzeczywista poprawe.
- Architektura, integrację wielosystemowe i decyzje o duzym wpływie: główna sesja Opus; `technical-advisor` jako niezależną kontrola, gdy druga opinia zmniejsza istotne ryzyko.
- DevOps: typowa diagnostyka moze byc analizowana przez główna sesje lub odpowiedniego agenta; `technical-advisor`/Opus dla zmian infrastruktury o duzym promieniu oddzialywania.
- Wybierz jednego agenta jako domyslnego recenzenta. Dodaj drugiego tylko wtedy, gdy sprawdza inny, niezalezny wymiar ryzyka. Nigdy nie uruchamiaj wszystkich agentow rutynowo.
- Po otrzymaniu wyników główna sesja ma je krytycznie zweryfikować, rozstrzygnąć rozbieżności i podsumować. Delegowanie nie przenosi odpowiedzialności za końcowy wynik.

### Uruchamianie i weryfikacja

Subagenci sa dostepni globalnie po instalacji. W Claude Code wybieraj ich po nazwie (np. `technical-advisor`, `database-reviewer`) albo poproś główna sesje o delegowanie do konkretnego typu. Definicje sa ladowane przez Claude Code jako subagenci; po instalacji uruchom ponownie sesje, jeśli nowi agenci nie pojawiaja sie na liscie.

Model z frontmatter jest modelem docelowym agenta. Rzeczywisty model i dostepnosc zależy od wersji Claude Code, konta i polityk organizacji; weryfikuj faktyczne wykonanie w interfejsie sesji lub `/tasks`. Nie raportuj delegowania, jeśli nie zostało wykonane.

## Dokumentacja Claude Code
- [Custom subagents - model selection and configuration](https://code.claude.com/docs/en/sub-agents)
- [Settings and model selection](https://code.claude.com/docs/en/settings)

## Kontrola wykonania
- W trakcie pracy sprawdzaj rzeczywisty model subagenta w widoku /tasks, jeśli jest dostepny w uzywanej wersji Claude Code.
- Nie zakładaj, ze model zostal zmieniony tylko dlatego, ze polecenie o tym wspomnialo.
- Raportuj delegowanie tylko wtedy, gdy rzeczywiście zostało wykonane.

## Zasada nadrzedna
Dobieraj najmniejszy model, ktory wiarygodnie wykona dane zadanie. Zachowuj Opus dla rozumowania, architektury i decyzji o wysokiej stawce; korzystaj z Sonnet do solidnej analizy i Haiku do prostych, powtarzalnych operacji.
