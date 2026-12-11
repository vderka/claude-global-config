# Komendy operacyjne Claude Code

Ten dokument jest jedynym źródłem prawdy dla wzorców komend używanych w rozmowie z Claude Code. Komendy są skrótami intencji i wyboru procedury, a nie aliasami powłoki ani automatycznymi uprawnieniami.

## Dostępne komendy

| Wzorzec | Znaczenie | Domyślny zakres |
|---|---|---|
| `SSH [CEL]` | Połączenie z nazwanym środowiskiem lub serwerem | Połączenie i odczyt/diagnostyka |
| `STATUS [ŚRODOWISKO]` | Sprawdzenie stanu środowiska | Wyłącznie odczyt |
| `LOGS [ŚRODOWISKO]` | Analiza logów | Wyłącznie odczyt |
| `TEST [ŚRODOWISKO]` | Uruchomienie odpowiednich testów | Bezpieczne testy; testy ze skutkami ubocznymi wymagają zgody |
| `PREVIEW [ŚRODOWISKO]` | Przygotowanie lub pokazanie podglądu | Bez automatycznego commita, pushu i wdrożenia |
| `COMMIT PUSH [ŚRODOWISKO]` | Uruchomienie procedury commit/push/wdrożenia | Każdy etap modyfikujący stan wymaga osobnej zgody |
| `BACKUP [ŚRODOWISKO]` | Przygotowanie kopii zapasowej | Utworzenie, nadpisanie lub transfer kopii wymaga zgody |
| `ROLLBACK [ŚRODOWISKO]` | Przygotowanie planu wycofania/przywrócenia | Wykonanie wymaga osobnej zgody |
| `DEL [ŚRODOWISKO]` | Procedura usuwania | Najpierw lista i skutki; wykonanie wymaga osobnej zgody |

## Parametry i nazwy

- `[CEL]` oznacza istniejącą nazwę środowiska, alias SSH lub nazwę serwera.
- `[ŚRODOWISKO]` oznacza środowisko zdefiniowane w konfiguracji danego projektu.
- Używaj wyłącznie nazw i aliasów faktycznie istniejących w konfiguracji projektu. Nie wymyślaj hostów, środowisk ani aliasów.
- DEV, TEST i PROD są typowymi nazwami, ale nie zakładaj, że każde repozytorium lub projekt ma wszystkie te środowiska. Nie zakładaj również, że STAGING istnieje, dopóki konfiguracja tego nie potwierdzi.
- Nie używaj i nie odtwarzaj wycofanego środowiska ani komendy GATE.

## Zasada nadrzędna: komenda nie jest zgodą

Wpisanie komendy określa zamiar użytkownika i zakres procedury. Nie stanowi samo w sobie zgody na operację zmieniającą stan.

Przed każdą taką operacją Claude musi przedstawić:
1. dokładne środowisko, host lub bazę;
2. cel i uzasadnienie operacji;
3. dokładne polecenie lub treść zmiany;
4. zakres plików, danych, usług lub zasobów;
5. przewidywany skutek, ryzyko i możliwość odtworzenia.

Dopiero po tym Claude czeka na jednoznaczne zatwierdzenie konkretnej operacji. Zgoda jest jednorazowa i dotyczy wyłącznie przedstawionego zakresu, parametrów, hosta i środowiska. Zmiana któregokolwiek z tych elementów wymaga nowej zgody.

Nie łącz zgody na kilka etapów w domyśle. Commit, push, wdrożenie, promocja na PROD, restart, zapis do bazy, backup, rollback i usunięcie są odrębnymi operacjami. Każda wymaga osobnego zatwierdzenia, chyba że użytkownik wyraźnie zatwierdził konkretny etap po jego opisaniu.

## Szczegółowe zachowanie

### `SSH [CEL]`
- Ustal nazwę hosta/aliasu, środowisko i właściwą konfigurację SSH.
- Połączenie nie daje uprawnienia do modyfikacji.
- Domyślnie wykonuj tylko odczyt i bezpieczną diagnostykę.
- Przed zmianą plików, konfiguracji, uprawnień, usług, sieci lub danych pokaż dokładne polecenie i uzyskaj zgodę.

### `STATUS [ŚRODOWISKO]`
- Sprawdź dostępność hosta i usług, status aplikacji, wersję wdrożenia, gałąź/commit (jeśli dotyczy) oraz istotne wskaźniki stanu.
- Nie restartuj usług, nie naprawiaj konfiguracji i nie zmieniaj stanu.
- Nie ujawniaj sekretów ani pełnych wartości poufnych zmiennych.

### `LOGS [ŚRODOWISKO]`
- Odczytuj tylko logi niezbędne do diagnozy i ogranicz zakres czasowy/rozmiar.
- Redaguj hasła, tokeny, klucze, identyfikatory sesji i zbędne dane osobowe.
- Nie czyść, nie rotuj, nie przenoś i nie modyfikuj logów bez osobnej zgody.

### `TEST [ŚRODOWISKO]`
- Najpierw rozpoznaj konfigurację testów, polecenia i ich skutki uboczne.
- Preferuj testy jednostkowe, statyczne i składniowe, które nie zmieniają współdzielonego stanu.
- Testy integracyjne, E2E, migracje, seedowanie, reset danych, obciążenie i testy wywołujące zewnętrzne systemy wymagają wcześniejszego przedstawienia planu i zgody.
- Nigdy nie uruchamiaj testów na PROD.

### `PREVIEW [ŚRODOWISKO]`
- Pokaż zmiany lub przygotuj podgląd bez automatycznego commita, pushu ani wdrożenia.
- Nie zapisuj na zdalnym serwerze tylko po to, aby utworzyć podgląd, bez wcześniejszego przedstawienia zakresu i uzyskania zgody.
- Nie traktuj PREVIEW jako zgody na zmianę danych lub konfiguracji.

### `COMMIT PUSH [ŚRODOWISKO]`
- Najpierw sprawdź stan Git, gałąź, diff, testy, konfigurację wdrożenia i dokładny cel.
- Przedstaw osobno plan commita, pushu i wdrożenia.
- Każdy etap wymaga odrębnej, jednoznacznej zgody po przedstawieniu jego szczegółów.
- Nie promuj automatycznie TEST do PROD. Promocja produkcyjna wymaga osobnego planu i zgody.
- Nie wykonuj force-push na `main`.

### `BACKUP [ŚRODOWISKO]`
- Ustal dokładny zakres danych/plików, metodę, lokalizację, retencję, szyfrowanie i wymagane miejsce.
- Przedstaw szacowany rozmiar, wpływ na system i sposób weryfikacji kopii.
- Utworzenie, nadpisanie, przeniesienie lub wysłanie kopii wymaga zgody.
- Nie zakładaj, że backup jest poprawny, dopóki nie przejdzie odpowiedniej weryfikacji.

### `ROLLBACK [ŚRODOWISKO]`
- Najpierw przygotuj plan: wersja źródłowa i docelowa, zakres, zależności, wpływ na dane i usługi, wymagane kopie oraz sposób weryfikacji.
- Wyjaśnij, że rollback kodu nie cofa automatycznie zmian schematu ani danych.
- Nie wykonuj rollbacku, odtwarzania kopii ani naprawy automatycznie po błędzie.
- Wykonanie wymaga osobnej, jednoznacznej zgody.

### `DEL [ŚRODOWISKO]`
- Najpierw pokaż dokładną listę elementów, pełne ścieżki, zakres, zależności i przewidywane skutki.
- Nie usuwaj niczego na podstawie ogólnej lub niejednoznacznej zgody.
- Wykonaj usunięcie dopiero po osobnym zatwierdzeniu dokładnie przedstawionej listy i operacji.
- Nie rozszerzaj zakresu i nie wykonuj automatycznego sprzątania po usunięciu.

## Raport po wykonaniu
Po zatwierdzonej operacji podaj środowisko, wykonane polecenia/etapy, wynik weryfikacji, ewentualne błędy i czynności, których nie wykonano. Wyraźnie odróżniaj fakty potwierdzone od przypuszczeń. Nie deklaruj sukcesu bez sprawdzenia stanu końcowego.
