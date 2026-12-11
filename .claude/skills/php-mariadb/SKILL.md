---
name: php-mariadb
description: Uniwersalne zasady pracy z PHP 8+, MariaDB/MySQL, Microsoft SQL Server, Bootstrap 5 i vanilla JavaScript. Używaj przy pisaniu, poprawianiu i przeglądzie kodu PHP, zapytań SQL, formularzy, AJAX i frontendu.
---

# PHP / SQL Development

## Zasady ogólne
- PHP 8+; preferuj `declare(strict_types=1);` i typowanie.
- Zachowuj istniejącą architekturę i minimalizuj zakres zmian.
- Przed zmianą przeanalizuj istniejący kod, zależności i przepływ danych.
- Nie przebudowuj działających rozwiązań bez uzasadnionej potrzeby.
- Dostosuj rozwiązanie do wersji PHP, bibliotek i środowiska projektu.
- Nie zakładaj istnienia konfiguracji ani narzędzi, których nie potwierdzono.

## Bazy danych
- MariaDB / MySQL: PDO + prepared statements.
- Microsoft SQL Server: używaj istniejącego mechanizmu połączenia (PDO_SQLSRV / sqlsrv).
- Nigdy nie sklejaj danych użytkownika z SQL.
- Waliduj dane wejściowe.
- Przy zmianach wielu rekordów stosuj transakcje, jeśli obsługuje je dany mechanizm i rodzaj operacji.
- Nie zmieniaj schematu bazy bez sprawdzenia zależności, kluczy obcych i indeksów.
- Uwzględniaj prefiks tabel właściwy dla projektu.
- Zachowuj kompatybilność z istniejącymi danymi i aplikacją.

## Migracje i operacje na bazie
- Migracja może być realizowana przez plik SQL, SSH, konsolę aplikacji lub narzędzie administracyjne. Nie narzucaj jednego sposobu.
- Przed wykonaniem zmiany danych lub schematu pokaż środowisko, host, bazę, dokładną treść SQL/polecenia, zakres, przewidywane skutki i ryzyko.
- Wykonanie wymaga jednoznacznej zgody użytkownika. Zgoda dotyczy wyłącznie przedstawionej operacji, parametrów i środowiska.
- Zmiana polecenia, parametrów, zakresu lub środowiska wymaga ponownej zgody.
- Nie uruchamiaj migracji automatycznie w CI/CD.
- Nie wykonuj automatycznego rollbacku ani dodatkowych napraw bez osobnej zgody.
- Po wykonaniu przedstaw wynik i zweryfikuj stan bazy. Nie deklaruj sukcesu bez sprawdzenia.

## Bezpieczeństwo
Zawsze zwracaj uwagę na:
- SQL Injection
- XSS
- CSRF
- IDOR / Broken Access Control
- session security
- path traversal
- command injection
- wycieki haseł, tokenów i danych

Dane z GET, POST, COOKIE, FILES i URL traktuj jako niezaufane.
- Nie umieszczaj sekretów w repozytorium, logach ani komunikatach diagnostycznych.
- Środowisko testowe z kopią danych nie może wysyłać maili, SMS-ów ani wywoływać systemów klienta.
- Nie zmieniaj wartości wysyłanych do zewnętrznego klienta bez wyraźnego polecenia.

## JavaScript
- Preferuj vanilla JavaScript.
- Nie dodawaj jQuery bez potrzeby.
- Używaj `fetch()`, `addEventListener()`, `querySelector()` itd.
- Obsługuj błędy AJAX/fetch.
- jQuery dopuszczalne tam, gdzie wymaga go istniejąca biblioteka, np. DataTables.

## Bootstrap i CSS
- Bootstrap 5.
- Preferuj istniejące klasy i komponenty.
- Korzystaj ze wspólnych komponentów i wzornika projektu.
- Nie dodawaj własnego CSS, jeśli Bootstrap lub istniejące style wystarczają.
- Nie duplikuj istniejących komponentów.

## Biblioteki zewnętrzne
- Korzystaj z centralnego rejestru bibliotek projektu.
- Nie wpisuj bezpośrednio adresów CDN do poszczególnych stron.
- Przed dodaniem biblioteki sprawdź, czy podobna funkcjonalność już istnieje.
- Nie aktualizuj wersji bibliotek bez uzasadnienia i sprawdzenia kompatybilności.

## UTF-8
- Używaj UTF-8 / `utf8mb4`.
- Zachowuj poprawną obsługę polskich znaków w PHP, HTML, JSON i bazach.
- Nie zmieniaj kodowania istniejących plików bez potrzeby.

## Git
- Nie wykonuj commitów ani pushy bez polecenia użytkownika.
- Nie wykonuj `git reset --hard`, `git clean -fd` ani `git push --force` bez zgody.
- Nie dodawaj informacji o AI ani `Co-Authored-By` do commitów.
- Opis commita zaczynaj od modułu w nawiasach kwadratowych, np. `[modul] Opis zmiany`.
- Przestrzegaj globalnych reguł Git i wdrożeń z `CLAUDE.md`.

## Testowanie i weryfikacja
Przed oddaniem zmian:
- sprawdź składnię PHP;
- sprawdź składnię JavaScript;
- uruchom dostępne testy automatyczne;
- sprawdź obsługę błędów i przypadki brzegowe;
- zweryfikuj zgodność z istniejącą architekturą;
- sprawdź lokalny widok aplikacji, jeśli środowisko jest dostępne.

Nie deklaruj wykonania testu, którego faktycznie nie uruchomiono.

## Zasada główna
Najpierw zrozum istniejący kod, potem go zmieniaj. Preferuj małą, bezpieczną zmianę zamiast przebudowy całego projektu.
