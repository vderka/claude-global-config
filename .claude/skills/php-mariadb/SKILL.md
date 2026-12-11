---
name: php-mariadb
description: Uniwersalne zasady pracy z PHP 8+, MariaDB/MySQL, Microsoft SQL Server, Bootstrap 5 i vanilla JavaScript. Uzywaj przy pisaniu, poprawianiu i przegladzie kodu PHP, zapytan SQL, formularzy, AJAX i frontendu.
---

# PHP / SQL Development

## Zasady ogolne
- PHP 8+; preferuj `declare(strict_types=1);` i typowanie.
- Zachowuj istniejaca architekture i minimalizuj zakres zmian.
- Przed zmiana przeanalizuj istniejacy kod, zaleznosci i przeplyw danych.
- Nie przebudowuj dzialajacych rozwiazan bez uzasadnionej potrzeby.
- Dostosuj rozwiazanie do wersji PHP, bibliotek i srodowiska projektu.
- Nie zakladaj istnienia konfiguracji ani narzedzi, ktorych nie potwierdzono.

## Bazy danych
- MariaDB / MySQL: PDO + prepared statements.
- Microsoft SQL Server: uzywaj istniejacego mechanizmu polaczenia (PDO_SQLSRV / sqlsrv).
- Nigdy nie sklejaj danych uzytkownika z SQL.
- Waliduj dane wejsciowe.
- Przy zmianach wielu rekordow stosuj transakcje, jesli obsluguje je dany mechanizm i rodzaj operacji.
- Nie zmieniaj schematu bazy bez sprawdzenia zaleznosci, kluczy obcych i indeksow.
- Uwzgledniaj prefiks tabel wlasciwy dla projektu.
- Zachowuj kompatybilnosc z istniejacymi danymi i aplikacja.

## Migracje i operacje na bazie
- Migracja moze byc realizowana przez plik SQL, SSH, konsole aplikacji lub narzedzie administracyjne. Nie narzucaj jednego sposobu.
- Przed wykonaniem zmiany danych lub schematu pokaz srodowisko, host, baze, dokladna tresc SQL/polecenia, zakres, przewidywane skutki i ryzyko.
- Wykonanie wymaga jednoznacznej zgody uzytkownika. Zgoda dotyczy wylacznie przedstawionej operacji, parametrow i srodowiska.
- Zmiana polecenia, parametrow, zakresu lub srodowiska wymaga ponownej zgody.
- Nie uruchamiaj migracji automatycznie w CI/CD.
- Nie wykonuj automatycznego rollbacku ani dodatkowych napraw bez osobnej zgody.
- Po wykonaniu przedstaw wynik i zweryfikuj stan bazy. Nie deklaruj sukcesu bez sprawdzenia.

## Bezpieczenstwo
Zawsze zwracaj uwage na:
- SQL Injection
- XSS
- CSRF
- IDOR / Broken Access Control
- session security
- path traversal
- command injection
- wycieki hasel, tokenow i danych

Dane z GET, POST, COOKIE, FILES i URL traktuj jako niezaufane.
- Nie umieszczaj sekretow w repozytorium, logach ani komunikatach diagnostycznych.
- Srodowisko testowe z kopia danych nie moze wysylac maili, SMS-ow ani wywolywac systemow klienta.
- Nie zmieniaj wartosci wysylanych do zewnetrznego klienta bez wyraznego polecenia.

## JavaScript
- Preferuj vanilla JavaScript.
- Nie dodawaj jQuery bez potrzeby.
- Uzywaj `fetch()`, `addEventListener()`, `querySelector()` itd.
- Obsluguj bledy AJAX/fetch.
- jQuery dopuszczalne tam, gdzie wymaga go istniejaca biblioteka, np. DataTables.

## Bootstrap i CSS
- Bootstrap 5.
- Preferuj istniejace klasy i komponenty.
- Korzystaj ze wspolnych komponentow i wzornika projektu.
- Nie dodawaj wlasnego CSS, jesli Bootstrap lub istniejace style wystarczaja.
- Nie duplikuj istniejacych komponentow.

## Biblioteki zewnetrzne
- Korzystaj z centralnego rejestru bibliotek projektu.
- Nie wpisuj bezposrednio adresow CDN do poszczegolnych stron.
- Przed dodaniem biblioteki sprawdz, czy podobna funkcjonalnosc juz istnieje.
- Nie aktualizuj wersji bibliotek bez uzasadnienia i sprawdzenia kompatybilnosci.

## UTF-8
- Uzywaj UTF-8 / `utf8mb4`.
- Zachowuj poprawna obsluge polskich znakow w PHP, HTML, JSON i bazach.
- Nie zmieniaj kodowania istniejacych plikow bez potrzeby.

## Git
- Nie wykonuj commitow ani pushy bez polecenia uzytkownika.
- Nie wykonuj `git reset --hard`, `git clean -fd` ani `git push --force` bez zgody.
- Nie dodawaj informacji o AI ani `Co-Authored-By` do commitow.
- Opis commita zaczynaj od modulu w nawiasach kwadratowych, np. `[modul] Opis zmiany`.
- Przestrzegaj globalnych regul Git i wdrozen z `CLAUDE.md`.

## Testowanie i weryfikacja
Przed oddaniem zmian:
- sprawdz skladnie PHP;
- sprawdz skladnie JavaScript;
- uruchom dostepne testy automatyczne;
- sprawdz obsluge bledow i przypadki brzegowe;
- zweryfikuj zgodnosc z istniejaca architektura;
- sprawdz lokalny widok aplikacji, jesli srodowisko jest dostepne.

Nie deklaruj wykonania testu, ktorego faktycznie nie uruchomiono.

## Zasada glowna
Najpierw zrozum istniejacy kod, potem go zmieniaj. Preferuj mala, bezpieczna zmiane zamiast przebudowy calego projektu.
