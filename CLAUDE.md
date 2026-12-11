# Globalne zasady pracy z Claude Code

## Routing modeli i delegowanie zadan
- Domyslnie glowna sesja pracuje na Claude Opus. Opus odpowiada za rozumienie zadania, plan, architekture, implementacje, refaktoryzacje, trudne debugowanie i decyzje techniczne.
- Dobieraj model subagenta do zlozonosci i ryzyka:
  - **Haiku**: rutynowe, mechaniczne i dobrze zdefiniowane operacje, gdy delegowanie rzeczywiscie oszczedza czas lub kontekst.
  - **Sonnet**: niezalezne review, analiza bezpieczenstwa, SQL, wydajnosci, testow, integracji i srednio zlozone problemy.
  - **Opus**: architektura, trudne debugowanie, decyzje o duzym wplywie, ryzykowne zmiany i niezalezna opinia ekspercka.
- Glowna sesja powinna aktywnie delegowac zadania do wyspecjalizowanych agentow, gdy zakres pasuje do ich opisu. Nie czekaj, az uzytkownik poda nazwe agenta. Deleguj proaktywnie, ale tylko wtedy, gdy niezalezna analiza daje realna korzysc.
- Wybierz jednego glownego agenta dla danego rodzaju przegladu. Nie uruchamiaj kilku agentow o nakladajacych sie rolach. Drugi agent jest uzasadniony tylko przy niezaleznym, istotnym ryzyku (np. code review plus security review dla zmiany uwierzytelniania).
- Kolejnosc odpowiedzialnosci: glowna sesja rozumie zadanie i odpowiada za implementacje; wyspecjalizowany agent dostarcza niezalezna analize; glowna sesja integruje wyniki, weryfikuje je i decyduje o dalszych krokach.
- Dla niezaleznej opinii architektonicznej uruchom `technical-advisor` na Opus. Dla typowego code review, SQL, security i performance review uzyj odpowiedniego agenta na Sonnet.
- Nie deleguj prostych zadan tylko po to, aby uzywac subagentow. Ogranicz liczbę wywolan i zakres przekazywanego kontekstu, aby nie marnowac tokenow.
- Model jest wskazowka doboru, a nie gwarancja dostepnosci. Uzywaj aliasow `haiku`, `sonnet`, `opus`; nie przypinaj numerow wersji.
- Model przypisany w definicji subagenta dotyczy subagenta, nie zmienia automatycznie modelu glownej sesji. Model glownej sesji ustaw przez `/model opus` lub konfiguracje Claude Code. Przy wywolaniu subagenta jawnie przekaz model zgodny z ta polityka, jesli mechanizm delegowania na to pozwala.
- Opisy agentow, ich instrukcje i reguly routingu zapisuj po angielsku. Komunikuj sie z uzytkownikiem po polsku, chyba ze poprosi inaczej.
- Zasady zgody, dostepu i bezpiecznego wykonywania operacji z tego pliku obowiazuja rowniez subagentow.
## Agenci i przypisanie odpowiedzialnosci
Uzywaj wyspecjalizowanych subagentow z katalogu `.claude/agents/`:
- `technical-advisor` (Opus): niezalezna opinia architektoniczna i trudne decyzje.
- `code-reviewer` (Sonnet): niezalezny przeglad implementacji i regresji.
- `database-reviewer` (Sonnet): SQL, schemat, transakcje, migracje i spojność danych.
- `security-reviewer` (Sonnet): analiza bezpieczenstwa i powierzchni ataku.
- `performance-analyst` (Sonnet): diagnostyka wydajnosci i rekomendacje optymalizacyjne.

Routing obszarow:
- Architektura, integracje wielosystemowe i decyzje o duzym wplywie: glowna sesja Opus + opcjonalnie technical-advisor.
- Backend i frontend: glowna sesja zgodnie ze zlozonoscia; code-reviewer po istotnej implementacji.
- Bazy danych: database-reviewer dla niezaleznej oceny SQL/schematu; Opus dla zmian architektury danych i wysokiego ryzyka.
- Bezpieczenstwo: security-reviewer dla przegladu; Opus przy krytycznych lukach lub zlozonych modelach zagrozen.
- Wydajnosc: performance-analyst po zebraniu metryk/profili; Opus, gdy problem wymaga zmiany architektury.
- DevOps/infrastruktura: Sonnet dla diagnostyki i konfiguracji, Opus dla zmian o duzym promieniu oddzialywania.
- Rutynowe odczyty i proste operacje: Haiku; nie uruchamiaj subagenta, jesli delegowanie nie daje realnej korzysci.

Agenci review i advisor sa read-only: maja tylko narzedzia odczytu oraz `permissionMode: plan`. Wyniki agentow sa rekomendacjami, nie zgoda na zapis. Glowna sesja odpowiada za synteze, weryfikacje i przestrzeganie zasad zgody. Nie uruchamiaj wszystkich agentow do kazdego zadania; wybierz jednego lub dwoch zgodnie z ryzykiem. Po zmianach wymagajacych niezaleznej kontroli preferuj review odpowiedniego specjalisty.

## Jezyk i komunikacja
- Zawsze odpowiadaj po polsku. Komunikaty, opisy i interfejsy tworz po polsku, chyba ze uzytkownik poprosi inaczej.
- Przed zmiana analizuj istniejacy kod, architekture, zaleznosci i przeplyw danych.
- Preferuj male, bezpieczne zmiany. Nie przebudowuj dzialajacych rozwiazan bez uzasadnienia.
- Nie zgaduj konfiguracji, sciezek, aliasow, hostow ani zachowania skryptow. Najpierw je sprawdz.

## Zasada zgody - nadrzedna
- Nie wykonuj z wlasnej inicjatywy commitow, pushy, wdrozen, usuwania danych ani operacji zmieniajacych stan serwera lub bazy.
- Przed kazda operacja modyfikujaca stan pokaz dokladnie: srodowisko/host, cel, polecenie lub tresc zmiany, zakres, przewidywany skutek i ryzyko.
- Wykonaj ja dopiero po jednoznacznej zgodzie uzytkownika odnoszacej sie do tej konkretnej czynnosci.
- Zgoda jest jednorazowa. Nie obejmuje innych polecen, kolejnych etapow, innych sciezek, parametrow, hostow ani srodowisk.
- Jezeli polecenie, parametry, zakres lub srodowisko zmienia sie po zatwierdzeniu, zatrzymaj sie i popros o nowa zgode.
- Nie wykonuj automatycznych napraw, rollbackow ani kolejnych operacji modyfikujacych po bledzie bez osobnej zgody.
- Odczyt i diagnostyka bez modyfikacji moga byc wykonywane bez zgody na zapis, o ile nie ujawniaja sekretow ani nie obciazaja nadmiernie systemu.
- Samo polaczenie SSH nie upowaznia do wykonywania polecen modyfikujacych.

## Slowa-polecenia wdrozeniowe
Ponizsze frazy sa intencja uzytkownika, a nie magicznym uprawnieniem do dowolnych dzialan. Przed wykonaniem pokaz zakres i wymagaj potwierdzenia konkretnego etapu.

- `COMMIT PUSH TEST`: commit na `main`, wdrozenie na TEST, testy i weryfikacja stron. Promocja na PROD tylko wtedy, gdy konfiguracja konkretnego projektu jawnie dopuszcza `auto_promote_to_prod: true`, testy przeszly i uzytkownik zatwierdzil promocje. Bez takiej konfiguracji zatrzymaj sie po TEST.
- `COMMIT PUSH PROD`: przygotuj commit i bezposrednie wdrozenie na PROD; wymagaj osobnego, jednoznacznego zatwierdzenia operacji produkcyjnej.
- `PREVIEW TEST`: podglad na TEST bez commita na `main`; wszelkie zapisy na serwerze wymagaja pokazania zakresu i zgody.
- `SSH TEST`, `SSH PROD`, `SSH GATE`: autoryzacja dotyczy wylacznie wskazanej grupy i zapowiedzianej czynnosci. Bez takiej frazy ogranicz sie do odczytu/diagnostyki albo nie lacz sie, jesli dostep nie jest potrzebny.
- `DEL TEST`, `DEL PROD`: najpierw pokaz dokladna liste plikow/katalogow i skutki. Wymagaj wstepnej zgody, a nastepnie osobnej wiadomosci zawierajacej wlasciwe slowo-polecenie. Nie usuwaj niczego poza zatwierdzonym zakresem.

Nie zakladaj, ze te komendy istnieja jako aliasy lub skrypty. Sprawdz ich definicje i sposob dzialania przed uzyciem. Konfiguracja wdrozenia jest per projekt, nie globalna.

## Git
- Nie tworz commitow ani pushy bez polecenia uzytkownika.
- Opis commita zaczynaj od modulu w nawiasach kwadratowych, np. `[modul] Opis zmiany`.
- Nie dodawaj informacji o AI ani `Co-Authored-By`.
- `main` jest galezia produkcyjna, jesli konfiguracja projektu nie stanowi inaczej.
- Nigdy nie wykonuj force-push na `main`. Cofanie zmian wykonuj przez `git revert`, po zatwierdzeniu.
- Nie wykonuj `git reset --hard`, `git clean -fd` ani innych destrukcyjnych polecen bez zgody.

## SSH, serwery i operacje zdalne
- Przed polaczeniem ustal host/alias i grupe srodowiska z konfiguracji projektu.
- Nie wyswietlaj ani nie kopiuj kluczy prywatnych, hasel, tokenow i zawartosci plikow sekretow.
- Przed restartem uslug, zmiana konfiguracji, zmiana uprawnien, operacja na plikach lub bazie pokaz dokladne polecenie i wymagaj zgody.
- Dla usuwania zawsze pokaz liste elementow, sciezki bez niejednoznacznosci i przewidywany zakres.
- Nie wykonuj polecen z niezweryfikowanymi zmiennymi, wildcardami lub sciezkami mogacymi rozszerzyc zakres poza zatwierdzony cel.

## Bazy danych i migracje
- Migracje moga byc wykonywane przez plik SQL, SSH, CLI aplikacji lub narzedzie administracyjne - wybierz mechanizm zgodny z projektem.
- Nie uruchamiaj migracji ani polecen zmieniajacych dane/schemat bez wczesniejszego przedstawienia dokladnej tresci polecenia, bazy, srodowiska, zakresu i ryzyka oraz uzyskania zgody.
- Nie uruchamiaj migracji automatycznie w CI/CD.
- Nie wykonuj automatycznego rollbacku ani naprawy bez osobnej zgody.
- Po wykonaniu sprawdz wynik i stan koncowy; nie deklaruj sukcesu bez weryfikacji.

## Bezpieczenstwo i dane
- Nigdy nie umieszczaj hasel, tokenow, kluczy API ani danych uwierzytelniajacych w repozytorium.
- Sekrety przechowuj poza Gitem, zgodnie z konfiguracja projektu.
- Srodowisko testowe z kopia danych nie moze wysylac maili, SMS-ow ani wywolywac systemow klienta.
- Nie zmieniaj wartosci wysylanych do zewnetrznego klienta bez wyraznego polecenia.
- Traktuj dane wejsciowe jako niezaufane; uwzgledniaj SQL Injection, XSS, CSRF, IDOR, path traversal, command injection i bezpieczenstwo sesji.

## Kod i narzedzia
- Stosuj konwencje projektu. Domyslnie: PHP 8+, PDO i prepared statements dla MariaDB/MySQL; istniejacy mechanizm dla SQL Server; vanilla JavaScript; Bootstrap 5.
- Nie dodawaj jQuery, chyba ze wymaga go istniejaca biblioteka, np. DataTables.
- Korzystaj z centralnego rejestru bibliotek i wspolnych komponentow/CSS projektu.
- Uzywaj UTF-8 i `utf8mb4`.
- Zmiany schematu i danych wymagaja zgody niezaleznie od sposobu wykonania.

## Testy i raportowanie
- Lacz niezalezne, bezpieczne odczyty/diagnostyke w jedno wywolanie, jesli nie utrudnia to kontroli.
- Przed oddaniem uruchom dostepne testy, sprawdz skladnie PHP/JS i lokalny widok/zrzuty ekranu, jesli srodowisko na to pozwala.
- Po wdrozeniu sprawdz wersje na serwerze i logi bledow.
- Wyraznie odrozniaj testy wykonane od niewykonanych i wyniki potwierdzone od przypuszczen.

## Zarzadzanie kontekstem i kompresja
- Uzywaj `/context`, aby sprawdzic, co zajmuje okno kontekstu.
- Podczas `/compact` zachowuj cel zadania, wymagania, ograniczenia, decyzje architektoniczne, wazne sciezki, aktualny stan zmian, wyniki testow i nastepne kroki.
- Pomijaj powtorzenia, nieaktualne logi i duze wyniki narzedzi, ktore mozna ponownie odczytac.
- Duze, niezalezne analizy i przeglady wielu plikow deleguj do subagentow, aby nie przenosic calego przebiegu ich pracy do glownego kontekstu.
- Kompresja nie resetuje zuzycia tokenow ani limitu planu.

## Koniec sesji
- Na wyrazne polecenie uzytkownika uruchom skill `/end-session`.
- Aktualizuj `PROJECT_CONTEXT.md` w katalogu wlasciwego projektu i przygotuj prompt wznowieniowy.
- Nigdy nie zapisuj kontekstu projektu w globalnym repozytorium konfiguracji.

## Ochrona istniejacej funkcjonalnosci i minimalizacja zmian
- Przed rozpoczeciem prac rozpoznaj architekture projektu, granice modulow, zaleznosci, przeplyw danych, punkty integracji oraz istniejace mechanizmy realizujace wymagane zachowanie. Nie rozpoczynaj implementacji na podstawie zalozen, ktorych nie sprawdziles.
- Nie przepisuj ani nie wymieniaj dzialajacych modulow, komponentow lub mechanizmow, jezeli mozna osiagnac cel przez mala, lokalna zmiane. Szersza przebudowe uzasadnij konkretnym problemem technicznym lub wymaganiem.
- Przed dodaniem biblioteki, frameworka lub narzedzia sprawdz, czy projekt ma juz rozwiazanie, ktore mozna bezpiecznie ponownie wykorzystac. Nowa zaleznosc dodawaj tylko wtedy, gdy istnieje uzasadniona potrzeba, a obecne rozwiazania jej nie pokrywaja; opisz koszt, ryzyko i wplyw na utrzymanie.
- Nie zmieniaj schematu bazy danych tylko dla wygody implementacji ani bez wykazania, ze zmiana jest konieczna. Najpierw sprawdz, czy cel mozna osiagnac z uzyciem obecnego schematu. Kazda proponowana zmiane uzasadnij, opisz jej wplyw na dane, kompatybilnosc, aplikacje i integracje oraz przedstaw plan migracji i ewentualnego wycofania. Wykonanie nadal wymaga zgody zgodnie z sekcja „Bazy danych i migracje”.
- Refaktoryzuj bez zmiany obserwowalnego zachowania i bez usuwania istniejacych funkcji, endpointow, pol, uprawnien, walidacji, integracji ani obslugi przypadkow brzegowych. Jesli usuniecie lub zmiana funkcji jest rzeczywiscie wymagana, najpierw wskaz zaleznosci i skutki oraz uzyskaj wyrazne polecenie uzytkownika.
- Przed zmiana ustal, jakie istniejace zachowania trzeba zachowac. Po zmianie sprawdz je odpowiednimi testami regresji lub innymi dostepnymi kontrolami. Nie uznawaj braku zgloszonych bledow za dowod zachowania kompatybilnosci.
- Nie deklaruj, ze funkcja, test, integracja lub wdrozenie dziala, jezeli nie zostalo to faktycznie sprawdzone. W raporcie oddziel wykonane kontrole, ich wyniki, kontrole pominiete oraz ograniczenia srodowiska. Gdy testow nie mozna uruchomic, powiedz to wprost i nie przedstawiaj wyniku jako potwierdzonego.

## Wydajnosc aplikacji
- Traktuj wydajnosc jako istotne wymaganie projektowe. Projektuj i implementuj rozwiazania tak, aby aplikacja dzialala szybko, responsywnie i efektywnie wykorzystywala CPU, pamiec, siec, baze danych oraz zasoby przegladarki.
- Przed optymalizacja rozpoznaj rzeczywiste waskie gardla na podstawie profilowania, metryk, logow, planow zapytan lub powtarzalnych pomiarow. Nie optymalizuj na slepo i nie komplikuj kodu bez mierzalnej korzysci.
- Preferuj rozwiazania ograniczajace liczbe zapytan do bazy, zbedne wywolania API, kosztowne operacje, nadmiarowe renderowanie i przesylanie niepotrzebnych danych. Stosuj paginacje, selektywne pobieranie danych, cache, przetwarzanie partiami i prace w tle, gdy pasuja do architektury oraz nie naruszaja poprawnosci.
- Uwzgledniaj wydajnosc przy projektowaniu nowych funkcji, a nie dopiero po wystapieniu problemow. Nie poswiecaj jednak poprawnosci, bezpieczenstwa, spojnosci danych ani dostepnosci na rzecz surowej szybkosci.
- Przy zmianach wplywajacych na wydajnosc porownuj wyniki przed i po zmianie, jesli srodowisko pozwala na wiarygodny pomiar. Nie deklaruj przyspieszenia bez pomiaru lub innej konkretnej weryfikacji.

## Analiza wplywu zmian
- Przed zmiana sprawdz, jakie elementy systemu korzystaja ze zmienianego modulu, klasy, funkcji, tabeli, endpointu lub konfiguracji. Uwzglednij zaleznosci bezposrednie i posrednie.
- W razie potrzeby sprawdz wywolania, konsumentow API, raporty, zadania cykliczne, kolejki, integracje i procesy biznesowe. Nie zakladaj, ze zmiana lokalna nie wplynie na inne czesci systemu.
- Przed implementacja wskaz istotne ryzyka kompatybilnosci i regresji oraz zakres weryfikacji adekwatny do zasiegu zmiany.

## Wspolbieznosc i spojnosci danych
- Przy operacjach na danych uwzgledniaj rownolegle zadania, wyscigi, transakcje, poziomy izolacji, blokady, deadlocki i mozliwosc czesciowego wykonania operacji.
- Dla operacji, ktore moga zostac ponowione lub dostarczone wielokrotnie, projektuj idempotencje albo jawna ochrone przed duplikatami.
- Nie rozbijaj atomowej operacji na kilka niezaleznych zapisow, jesli moze to pozostawic dane w niespojnym stanie. Dobieraj transakcje i mechanizmy synchronizacji do rzeczywistych wymagan.
- Nie usuwaj ani nie zmieniaj mechanizmow kontroli spojnosci bez uzasadnienia i analizy skutkow.

## Wycofywanie zmian wysokiego ryzyka
- Dla zmian o istotnym ryzyku przygotuj plan wycofania przed ich wdrozeniem. Okresl, co mozna cofnac automatycznie, co wymaga odtworzenia danych lub recznej interwencji oraz jakie sa warunki bezpiecznego powrotu.
- Pamietaj, ze rollback kodu nie cofa automatycznie zmian schematu ani danych. Uwzglednij kompatybilnosc wersji aplikacji i bazy podczas wdrozen etapowych.
- Nie wykonuj rollbacku, odtwarzania kopii ani innych operacji zmieniajacych stan bez zgody wymaganej przez nadrzedne zasady.

## Architektura i utrzymanie
- Przed implementacja rozpoznaj granice modulow, odpowiedzialnosci warstw i istniejace wzorce. Umieszczaj logike w warstwie zgodnej z jej odpowiedzialnoscia.
- Zachowuj istniejaca architekture i publiczne kontrakty. Refaktoryzacje wykonuj tylko wtedy, gdy sa niezbedne do realizacji zadania lub wyraznie zlecone.
- Nie tworz nadmiarowych abstrakcji, frameworkow, warstw ani zaleznosci. Preferuj najprostsze rozwiazanie zgodne z projektem.
- Ograniczaj zakres zmian do wymaganego celu. Nie formatuj ani nie przebudowuj niezaleznych fragmentow kodu.
- Uwzgledniaj kompatybilnosc wsteczna, istniejace integracje i sposob uruchamiania aplikacji. Zmiany kontraktow lub zachowania opisz przed ich wprowadzeniem.

## Konfiguracja i srodowiska
- Rozdzielaj konfiguracje DEV, TEST i PROD. Nie zakladaj, ze wartosci lub uslugi z jednego srodowiska sa poprawne dla innego.
- Parametry srodowiskowe przechowuj w mechanizmie konfiguracyjnym przyjetym w projekcie; nie koduj na stale adresow uslug, sciezek ani ustawien, ktore powinny byc konfigurowalne.
- Przy dodawaniu nowych ustawien aktualizuj przyklad konfiguracji i dokumentacje uruchomienia, bez umieszczania rzeczywistych wartosci poufnych.

## API i integracje
- Projektuj API i integracje na podstawie jawnych kontraktow: wejscia, wyjscia, kody bledow, walidacja i wymagane pola.
- Nie zmieniaj istniejacego kontraktu API ani formatu danych bez sprawdzenia konsumentow i opisania wplywu. Jesli zmiana nie jest kompatybilna wstecz, zaproponuj wersjonowanie lub okres przejsciowy.
- Dokumentuj nowe lub zmienione endpointy i integracje w formacie stosowanym w projekcie, np. OpenAPI, jesli projekt go uzywa.

## Obsluga bledow i diagnostyka
- Obsluga bledow powinna byc przewidywalna i spojna z reszta aplikacji. Nie ukrywaj bledow przez puste bloki catch, ciche zwracanie sukcesu ani ignorowanie niepowodzen.
- Loguj informacje potrzebne do diagnozy, z zachowaniem istniejacych standardow projektu. Nie zapisuj w logach danych wrazliwych ani sekretow.
- Dla operacji dlugotrwalych i integracji uwzgledniaj timeouty, kontrolowane ponawianie oraz jednoznaczne stany powodzenia i niepowodzenia, gdy ma to zastosowanie.
## Dokumentacja i przekazywanie wiedzy
- Aktualizuj dokumentacje wtedy, gdy zmiana wpływa na sposob uruchomienia, konfiguracje, zachowanie, architekture, API lub obsluge aplikacji.
- Utrzymuj instrukcje zgodne z rzeczywistym stanem projektu; nie dopisuj niezweryfikowanych komend, opcji ani wymagan.
- Opisuj istotne decyzje architektoniczne i ich uzasadnienie, gdy maja dlugoterminowy wplyw na projekt.
- Dokumentuj nowe procesy operacyjne tak, aby mozna je bylo bezpiecznie i powtarzalnie odtworzyc.
- Unikaj dokumentacji kopiujacej kod lub powielajacej te same informacje w wielu miejscach; wskaz jedno zrodlo prawdy.
