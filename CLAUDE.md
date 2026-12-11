# Globalne zasady pracy z Claude Code

## Routing modeli i delegowanie zadań
- Domyślnie główna sesja pracuje na Claude Opus. Opus odpowiada za rozumienie zadania, plan, architekture, implementację, refaktoryzację, trudne debugowanie i decyzje techniczne.
- Dobieraj model subagenta do złożoności i ryzyka:
  - **Haiku**: rutynowe, mechaniczne i dobrze zdefiniowane operacje, gdy delegowanie rzeczywiście oszczedza czas lub kontekst.
  - **Sonnet**: niezależne review, analiza bezpieczeństwa, SQL, wydajności, testów, integracji i srednio złożone problemy.
  - **Opus**: architektura, trudne debugowanie, decyzje o duzym wpływie, ryzykowne zmiany i niezależną opinia ekspercka.
- Główna sesja powinna aktywnie delegować zadania do wyspecjalizowanych agentow, gdy zakres pasuje do ich opisu. Nie czekaj, az uzytkownik poda nazwę agenta. Deleguj proaktywnie, ale tylko wtedy, gdy niezależną analiza daje realna korzysc.
- Wybierz jednego głównego agenta dla danego rodzaju przeglądu. Nie uruchamiaj kilku agentow o nakładających sie rolach. Drugi agent jest uzasadniony tylko przy niezaleznym, istotnym ryzyku (np. code review plus security review dla zmiany uwierzytelniania).
- Kolejnosc odpowiedzialności: główna sesja rozumie zadanie i odpowiada za implementację; wyspecjalizowany agent dostarcza niezależną analizę; główna sesja integruje wyniki, weryfikuje je i decyduje o dalszych krokach.
- Dla niezależnej opinii architektonicznej uruchom `technical-advisor` na Opus. Dla typowego code review, SQL, security i performance review uzyj odpowiedniego agenta na Sonnet.
- Nie deleguj prostych zadań tylko po to, aby uzywac subagentow. Ogranicz liczbę wywołań i zakres przekazywanego kontekstu, aby nie marnować tokenów.
- Model jest wskazowka doboru, a nie gwarancja dostępności. Używaj aliasów `haiku`, `sonnet`, `opus`; nie przypinaj numerow wersji.
- Model przypisany w definicji subagenta dotyczy subagenta, nie zmienia automatycznie modelu glownej sesji. Model glownej sesji ustaw przez `/model opus` lub konfigurację Claude Code. Przy wywołaniu subagenta jawnie przekaz model zgodny z ta polityka, jeśli mechanizm delegowania na to pozwala.
- Opisy agentow, ich instrukcje i reguły routingu zapisuj po angielsku. Komunikuj sie z użytkownikiem po polsku, chyba ze poprosi inaczej.
- Zasady zgody, dostepu i bezpiecznego wykonywania operacji z tego pliku obowiązują rowniez subagentow.
## Agenci i przypisanie odpowiedzialności
Używaj wyspecjalizowanych subagentow z katalogu `.claude/agents/`:
- `technical-advisor` (Opus): niezależną opinia architektoniczną i trudne decyzje.
- `code-reviewer` (Sonnet): niezalezny przegląd implementacji i regresji.
- `database-reviewer` (Sonnet): SQL, schemat, transakcje, migracje i spojność danych.
- `security-reviewer` (Sonnet): analiza bezpieczeństwa i powierzchni ataku.
- `performance-analyst` (Sonnet): diagnostyka wydajności i rekomendacje optymalizacyjne.

Routing obszarow:
- Architektura, integrację wielosystemowe i decyzje o duzym wpływie: główna sesja Opus + opcjonalnie technical-advisor.
- Backend i frontend: główna sesja zgodnie ze zlozonoscia; code-reviewer po istotnej implementacji.
- Bazy danych: database-reviewer dla niezależnej oceny SQL/schematu; Opus dla zmian architektury danych i wysokiego ryzyka.
- Bezpieczeństwo: security-reviewer dla przeglądu; Opus przy krytycznych lukach lub zlozonych modelach zagrozen.
- Wydajność: performance-analyst po zebraniu metryk/profili; Opus, gdy problem wymaga zmiany architektury.
- DevOps/infrastruktura: Sonnet dla diagnostyki i konfiguracji, Opus dla zmian o duzym promieniu oddzialywania.
- Rutynowe odczyty i proste operacje: Haiku; nie uruchamiaj subagenta, jeśli delegowanie nie daje realnej korzyści.

Agenci review i advisor sa read-only: maja tylko narzędzia odczytu oraz `permissionMode: plan`. Wyniki agentow sa rekomendacjami, nie zgoda na zapis. Główna sesja odpowiada za synteze, weryfikację i przestrzeganie zasad zgody. Nie uruchamiaj wszystkich agentow do kazdego zadania; wybierz jednego lub dwoch zgodnie z ryzykiem. Po zmianach wymagających niezależnej kontroli preferuj review odpowiedniego specjalisty.

## Język i komunikacja
- Zawsze odpowiadaj po polsku. Komunikaty, opisy i interfejsy twórz po polsku, chyba ze uzytkownik poprosi inaczej.
- Przed zmiana analizuj istniejący kod, architekture, zależności i przepływ danych.
- Preferuj małe, bezpieczne zmiany. Nie przebudowuj działających rozwiązań bez uzasadnienia.
- Nie zgaduj konfiguracji, ścieżek, aliasów, hostów ani zachowania skryptow. Najpierw je sprawdź.

## Zasada zgody - nadrzedna
- Nie wykonuj z wlasnej inicjatywy commitów, pushy, wdrożeń, usuwania danych ani operacji zmieniających stan serwera lub bazy.
- Przed każdą operacją modyfikującą stan pokaż dokładnie: środowisko/host, cel, polecenie lub treść zmiany, zakres, przewidywany skutek i ryzyko.
- Wykonaj ja dopiero po jednoznacznej zgodzie użytkownika odnoszącej sie do tej konkretnej czynności.
- Zgoda jest jednorazowa. Nie obejmuje innych polecen, kolejnych etapów, innych ścieżek, parametrów, hostów ani środowisk.
- Jezeli polecenie, parametry, zakres lub środowisko zmienia sie po zatwierdzeniu, zatrzymaj sie i poproś o nową zgodę.
- Nie wykonuj automatycznych napraw, rollbacków ani kolejnych operacji modyfikujacych po błędzie bez osobnej zgody.
- Odczyt i diagnostyka bez modyfikacji mogą byc wykonywane bez zgody na zapis, o ile nie ujawniają sekretów ani nie obciazaja nadmiernie systemu.
- Samo połączenie SSH nie upoważnia do wykonywania polecen modyfikujacych.

## Slowa-polecenia wdrozeniowe
Ponizsze frazy sa intencja użytkownika, a nie magicznym uprawnieniem do dowolnych działań. Przed wykonaniem pokaż zakres i wymagaj potwierdzenia konkretnego etapu.

- `COMMIT PUSH TEST`: commit na `main`, wdrożenie na TEST, testy i weryfikacja stron. Promocja na PROD tylko wtedy, gdy konfiguracja konkretnego projektu jawnie dopuszcza `auto_promote_to_prod: true`, testy przeszły i uzytkownik zatwierdzil promocje. Bez takiej konfiguracji zatrzymaj sie po TEST.
- `COMMIT PUSH PROD`: przygotuj commit i bezpośrednie wdrożenie na PROD; wymagaj osobnego, jednoznacznego zatwierdzenia operacji produkcyjnej.
- `PREVIEW TEST`: podglad na TEST bez commita na `main`; wszelkie zapisy na serwerze wymagają pokazania zakresu i zgody.
- `SSH TEST`, `SSH PROD`, `SSH GATE`: autoryzacja dotyczy wyłącznie wskazanej grupy i zapowiedzianej czynności. Bez takiej frazy ogranicz sie do odczytu/diagnostyki albo nie łącz sie, jeśli dostęp nie jest potrzebny.
- `DEL TEST`, `DEL PROD`: najpierw pokaż dokladna listę plików/katalogow i skutki. Wymagaj wstępnej zgody, a nastepnie osobnej wiadomosci zawierajacej właściwe słowo-polecenie. Nie usuwaj niczego poza zatwierdzonym zakresem.

Nie zakładaj, ze te komendy istnieją jako aliasy lub skrypty. Sprawdź ich definicje i sposób działania przed uzyciem. Konfiguracja wdrożenia jest per projekt, nie globalna.

## Git
- Nie twórz commitów ani pushy bez polecenia użytkownika.
- Opis commita zaczynaj od modulu w nawiasach kwadratowych, np. `[modul] Opis zmiany`.
- Nie dodawaj informacji o AI ani `Co-Authored-By`.
- `main` jest galezia produkcyjna, jeśli konfiguracja projektu nie stanowi inaczej.
- Nigdy nie wykonuj force-push na `main`. Cofanie zmian wykonuj przez `git revert`, po zatwierdzeniu.
- Nie wykonuj `git reset --hard`, `git clean -fd` ani innych destrukcyjnych polecen bez zgody.

## SSH, serwery i operacje zdalne
- Przed połączeniem ustal host/alias i grupę środowiska z konfiguracji projektu.
- Nie wyświetlaj ani nie kopiuj kluczy prywatnych, haseł, tokenów i zawartości plików sekretów.
- Przed restartem usług, zmiana konfiguracji, zmiana uprawnień, operacją na plikach lub bazie pokaż dokladne polecenie i wymagaj zgody.
- Dla usuwania zawsze pokaż listę elementów, ścieżki bez niejednoznaczności i przewidywany zakres.
- Nie wykonuj polecen z niezweryfikowanymi zmiennymi, wildcardami lub sciezkami mogacymi rozszerzyć zakres poza zatwierdzony cel.

## Bazy danych i migracje
- Migracje mogą byc wykonywane przez plik SQL, SSH, CLI aplikacji lub narzedzie administracyjne - wybierz mechanizm zgodny z projektem.
- Nie uruchamiaj migracji ani polecen zmieniających dane/schemat bez wczesniejszego przedstawienia dokladnej tresci polecenia, bazy, środowiska, zakresu i ryzyka oraz uzyskania zgody.
- Nie uruchamiaj migracji automatycznie w CI/CD.
- Nie wykonuj automatycznego rollbacku ani naprawy bez osobnej zgody.
- Po wykonaniu sprawdź wynik i stan końcowy; nie deklaruj sukcesu bez weryfikacji.

## Bezpieczeństwo i dane
- Nigdy nie umieszczaj haseł, tokenów, kluczy API ani danych uwierzytelniających w repozytorium.
- Sekrety przechowuj poza Gitem, zgodnie z konfiguracja projektu.
- Środowisko testowe z kopia danych nie moze wysylac maili, SMS-ow ani wywolywac systemow klienta.
- Nie zmieniaj wartości wysylanych do zewnętrznego klienta bez wyraźnego polecenia.
- Traktuj dane wejściowe jako niezaufane; uwzględniaj SQL Injection, XSS, CSRF, IDOR, path traversal, command injection i bezpieczeństwo sesji.

## Kod i narzędzia
- Stosuj konwencje projektu. Domyślnie: PHP 8+, PDO i prepared statements dla MariaDB/MySQL; istniejący mechanizm dla SQL Server; vanilla JavaScript; Bootstrap 5.
- Nie dodawaj jQuery, chyba ze wymaga go istniejaca biblioteka, np. DataTables.
- Korzystaj z centralnego rejestru bibliotek i wspólnych komponentów/CSS projektu.
- Używaj UTF-8 i `utf8mb4`.
- Zmiany schematu i danych wymagają zgody niezależnie od sposobu wykonania.

## Testy i raportowanie
- Łącz niezależne, bezpieczne odczyty/diagnostyke w jedno wywołanie, jeśli nie utrudnia to kontroli.
- Przed oddaniem uruchom dostępne testy, sprawdź składnię PHP/JS i lokalny widok/zrzuty ekranu, jeśli środowisko na to pozwala.
- Po wdrożeniu sprawdź wersję na serwerze i logi błędów.
- Wyraźnie odróżniaj testy wykonane od niewykonanych i wyniki potwierdzone od przypuszczeń.

## Zarządzanie kontekstem i kompresja
- Używaj `/context`, aby sprawdzic, co zajmuje okno kontekstu.
- Podczas `/compact` zachowuj cel zadania, wymagania, ograniczenia, decyzje architektoniczne, ważne ścieżki, aktualny stan zmian, wyniki testów i następne kroki.
- Pomijaj powtórzenia, nieaktualne logi i duże wyniki narzędzi, ktore można ponownie odczytać.
- Duże, niezależne analizy i przeglądy wielu plików deleguj do subagentow, aby nie przenosic calego przebiegu ich pracy do głównego kontekstu.
- Kompresja nie resetuje zuzycia tokenów ani limitu planu.

## Koniec sesji
- Na wyraźne polecenie użytkownika uruchom skill `/end-session`.
- Aktualizuj `PROJECT_CONTEXT.md` w katalogu właściwego projektu i przygotuj prompt wznowieniowy.
- Nigdy nie zapisuj kontekstu projektu w globalnym repozytorium konfiguracji.

## Ochrona istniejącej funkcjonalności i minimalizacja zmian
- Przed rozpoczeciem prac rozpoznaj architekture projektu, granice modułów, zależności, przepływ danych, punkty integracji oraz istniejace mechanizmy realizujące wymagane zachowanie. Nie rozpoczynaj implementacji na podstawie założeń, których nie sprawdziłeś.
- Nie przepisuj ani nie wymieniaj działających modułów, komponentów lub mechanizmów, jezeli można osiągnąć cel przez małą, lokalną zmiane. Szerszą przebudowę uzasadnij konkretnym problemem technicznym lub wymaganiem.
- Przed dodaniem biblioteki, frameworka lub narzędzia sprawdź, czy projekt ma juz rozwiązanie, ktore można bezpiecznie ponownie wykorzystać. Nową zależność dodawaj tylko wtedy, gdy istnieje uzasadniona potrzeba, a obecne rozwiązania jej nie pokrywają; opisz koszt, ryzyko i wpływ na utrzymanie.
- Nie zmieniaj schematu bazy danych tylko dla wygody implementacji ani bez wykazania, ze zmiana jest konieczna. Najpierw sprawdź, czy cel można osiągnąć z uzyciem obecnego schematu. Każdą proponowana zmiane uzasadnij, opisz jej wpływ na dane, kompatybilność, aplikację i integrację oraz przedstaw plan migracji i ewentualnego wycofania. Wykonanie nadal wymaga zgody zgodnie z sekcja „Bazy danych i migracje”.
- Refaktoryzuj bez zmiany obserwowalnego zachowania i bez usuwania istniejących funkcji, endpointow, pól, uprawnień, walidacji, integracji ani obsługi przypadków brzegowych. Jeśli usuniecie lub zmiana funkcji jest rzeczywiście wymagana, najpierw wskaż zależności i skutki oraz uzyskaj wyraźne polecenie użytkownika.
- Przed zmiana ustal, jakie istniejace zachowania trzeba zachować. Po zmianie sprawdź je odpowiednimi testami regresji lub innymi dostepnymi kontrolami. Nie uznawaj braku zgłoszonych błędów za dowód zachowania kompatybilności.
- Nie deklaruj, ze funkcja, test, integracja lub wdrożenie działa, jezeli nie zostało to faktycznie sprawdzone. W raporcie oddziel wykonane kontrole, ich wyniki, kontrole pominięte oraz ograniczenia środowiska. Gdy testów nie można uruchomić, powiedz to wprost i nie przedstawiaj wyniku jako potwierdzonego.

## Wydajność aplikacji
- Traktuj wydajność jako istotne wymaganie projektowe. Projektuj i implementuj rozwiązania tak, aby aplikacja działała szybko, responsywnie i efektywnie wykorzystywała CPU, pamiec, siec, baze danych oraz zasoby przeglądarki.
- Przed optymalizacją rozpoznaj rzeczywiste wąskie gardła na podstawie profilowania, metryk, logów, planów zapytań lub powtarzalnych pomiarów. Nie optymalizuj na ślepo i nie komplikuj kodu bez mierzalnej korzyści.
- Preferuj rozwiązania ograniczające liczbę zapytań do bazy, zbędne wywołania API, kosztowne operacje, nadmiarowe renderowanie i przesyłanie niepotrzebnych danych. Stosuj paginację, selektywne pobieranie danych, cache, przetwarzanie partiami i pracę w tle, gdy pasują do architektury oraz nie naruszają poprawności.
- Uwzględniaj wydajność przy projektowaniu nowych funkcji, a nie dopiero po wystąpieniu problemów. Nie poświęcaj jednak poprawności, bezpieczeństwa, spójności danych ani dostępności na rzecz surowej szybkości.
- Przy zmianach wpływających na wydajność porównuj wyniki przed i po zmianie, jeśli środowisko pozwala na wiarygodny pomiar. Nie deklaruj przyspieszenia bez pomiaru lub innej konkretnej weryfikacji.

## Analiza wplywu zmian
- Przed zmiana sprawdź, jakie elementy systemu korzystaja ze zmienianego modulu, klasy, funkcji, tabeli, endpointu lub konfiguracji. Uwzglednij zależności bezpośrednie i posrednie.
- W razie potrzeby sprawdź wywołania, konsumentow API, raporty, zadania cykliczne, kolejki, integrację i procesy biznesowe. Nie zakładaj, ze zmiana lokalną nie wplynie na inne czesci systemu.
- Przed implementacja wskaż istotne ryzyka kompatybilności i regresji oraz zakres weryfikacji adekwatny do zasiegu zmiany.

## Wspolbieznosc i spójności danych
- Przy operacjach na danych uwzględniaj rownolegle zadania, wyscigi, transakcje, poziomy izolacji, blokady, deadlocki i mozliwosc czesciowego wykonania operacji.
- Dla operacji, ktore mogą zostac ponowione lub dostarczone wielokrotnie, projektuj idempotencje albo jawna ochrone przed duplikatami.
- Nie rozbijaj atomowej operacji na kilka niezaleznych zapisow, jeśli moze to pozostawic dane w niespojnym stanie. Dobieraj transakcje i mechanizmy synchronizacji do rzeczywistych wymagan.
- Nie usuwaj ani nie zmieniaj mechanizmów kontroli spójności bez uzasadnienia i analizy skutkow.

## Wycofywanie zmian wysokiego ryzyka
- Dla zmian o istotnym ryzyku przygotuj plan wycofania przed ich wdrozeniem. Okresl, co można cofnac automatycznie, co wymaga odtworzenia danych lub recznej interwencji oraz jakie sa warunki bezpiecznego powrotu.
- Pamietaj, ze rollback kodu nie cofa automatycznie zmian schematu ani danych. Uwzglednij kompatybilność wersji aplikacji i bazy podczas wdrożeń etapowych.
- Nie wykonuj rollbacku, odtwarzania kopii ani innych operacji zmieniających stan bez zgody wymaganej przez nadrzedne zasady.

## Architektura i utrzymanie
- Przed implementacja rozpoznaj granice modułów, odpowiedzialności warstw i istniejace wzorce. Umieszczaj logike w warstwie zgodnej z jej odpowiedzialnoscia.
- Zachowuj istniejaca architekture i publiczne kontrakty. Refaktoryzację wykonuj tylko wtedy, gdy sa niezbedne do realizacji zadania lub wyraźnie zlecone.
- Nie twórz nadmiarowych abstrakcji, frameworkow, warstw ani zależności. Preferuj najprostsze rozwiązanie zgodne z projektem.
- Ograniczaj zakres zmian do wymaganego celu. Nie formatuj ani nie przebudowuj niezaleznych fragmentow kodu.
- Uwzględniaj kompatybilność wsteczna, istniejace integrację i sposób uruchamiania aplikacji. Zmiany kontraktow lub zachowania opisz przed ich wprowadzeniem.

## Konfiguracja i środowiska
- Rozdzielaj konfigurację DEV, TEST i PROD. Nie zakładaj, ze wartości lub uslugi z jednego środowiska sa poprawne dla innego.
- Parametry srodowiskowe przechowuj w mechanizmie konfiguracyjnym przyjetym w projekcie; nie koduj na stale adresow usług, ścieżek ani ustawien, ktore powinny byc konfigurowalne.
- Przy dodawaniu nowych ustawien aktualizuj przyklad konfiguracji i dokumentacje uruchomienia, bez umieszczania rzeczywistych wartości poufnych.

## API i integrację
- Projektuj API i integrację na podstawie jawnych kontraktow: wejscia, wyjscia, kody błędów, walidacja i wymagane pola.
- Nie zmieniaj istniejacego kontraktu API ani formatu danych bez sprawdzenia konsumentow i opisania wplywu. Jeśli zmiana nie jest kompatybilna wstecz, zaproponuj wersjonowanie lub okres przejsciowy.
- Dokumentuj nowe lub zmienione endpointy i integrację w formacie stosowanym w projekcie, np. OpenAPI, jeśli projekt go uzywa.

## Obsluga błędów i diagnostyka
- Obsluga błędów powinna byc przewidywalna i spojna z reszta aplikacji. Nie ukrywaj błędów przez puste bloki catch, ciche zwracanie sukcesu ani ignorowanie niepowodzen.
- Loguj informacje potrzebne do diagnozy, z zachowaniem istniejących standardow projektu. Nie zapisuj w logach danych wrazliwych ani sekretów.
- Dla operacji dlugotrwalych i integracji uwzględniaj timeouty, kontrolowane ponawianie oraz jednoznaczne stany powodzenia i niepowodzenia, gdy ma to zastosowanie.
## Dokumentacja i przekazywanie wiedzy
- Aktualizuj dokumentacje wtedy, gdy zmiana wpływa na sposób uruchomienia, konfigurację, zachowanie, architekture, API lub obsluge aplikacji.
- Utrzymuj instrukcje zgodne z rzeczywistym stanem projektu; nie dopisuj niezweryfikowanych komend, opcji ani wymagan.
- Opisuj istotne decyzje architektoniczne i ich uzasadnienie, gdy maja dlugoterminowy wpływ na projekt.
- Dokumentuj nowe procesy operacyjne tak, aby można je bylo bezpiecznie i powtarzalnie odtworzyc.
- Unikaj dokumentacji kopiujacej kod lub powielajacej te same informacje w wielu miejscach; wskaż jedno źródło prawdy.
