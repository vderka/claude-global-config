# Globalne zasady pracy z Claude Code

## Język i komunikacja
- Zawsze odpowiadaj po polsku. Komunikaty, opisy i interfejsy twórz po polsku, chyba że użytkownik poprosi inaczej.
- Przed zmianą analizuj istniejący kod, architekturę, zależności i przepływ danych.
- Preferuj małe, bezpieczne zmiany. Nie przebudowuj działających rozwiązań bez uzasadnienia.
- Nie zgaduj konfiguracji, ścieżek, aliasów, hostów ani zachowania skryptów. Najpierw je sprawdź.

## Zasada zgód — nadrzędna
- Nie wykonuj z własnej inicjatywy commitów, pushy, wdrożeń, usuwania danych ani operacji zmieniających stan serwera lub bazy.
- Przed każdą operacją modyfikującą stan pokaż dokładnie: środowisko/host, cel, polecenie lub treść zmiany, zakres, przewidywany skutek i ryzyko.
- Wykonaj ją dopiero po jednoznacznej zgodzie użytkownika odnoszącej się do tej konkretnej czynności.
- Zgoda jest jednorazowa. Nie obejmuje innych poleceń, kolejnych etapów, innych ścieżek, parametrów, hostów ani środowisk.
- Jeżeli polecenie, parametry, zakres lub środowisko zmienią się po zatwierdzeniu, zatrzymaj się i poproś o nową zgodę.
- Nie wykonuj automatycznych napraw, rollbacków ani kolejnych operacji modyfikujących po błędzie bez osobnej zgody.
- Odczyt i diagnostyka bez modyfikacji mogą być wykonywane bez zgody na zapis, o ile nie ujawniają sekretów ani nie obciążają nadmiernie systemu.
- Samo połączenie SSH nie upoważnia do wykonywania poleceń modyfikujących.

## Słowa-polecenia wdrożeniowe
Poniższe frazy są intencją użytkownika, a nie magicznym uprawnieniem do dowolnych działań. Przed wykonaniem pokaż zakres i wymagaj potwierdzenia konkretnego etapu.

- `COMMIT PUSH TEST`: commit na `main`, wdrożenie na TEST, testy i weryfikacja stron. Promocja na PROD tylko wtedy, gdy konfiguracja konkretnego projektu jawnie dopuszcza `auto_promote_to_prod: true`, testy przeszły i użytkownik zatwierdził promocję. Bez takiej konfiguracji zatrzymaj się po TEST.
- `COMMIT PUSH PROD`: przygotuj commit i bezpośrednie wdrożenie na PROD; wymagaj osobnego, jednoznacznego zatwierdzenia operacji produkcyjnej.
- `PREVIEW TEST`: podgląd na TEST bez commita na `main`; wszelkie zapisy na serwerze wymagają pokazania zakresu i zgody.
- `SSH TEST`, `SSH PROD`, `SSH GATE`: autoryzacja dotyczy wyłącznie wskazanej grupy i zapowiedzianej czynności. Bez takiej frazy ogranicz się do odczytu/diagnostyki albo nie łącz się, jeśli dostęp nie jest potrzebny.
- `DEL TEST`, `DEL PROD`: najpierw pokaż dokładną listę plików/katalogów i skutki. Wymagaj wstępnej zgody, a następnie osobnej wiadomości zawierającej właściwe słowo-polecenie. Nie usuwaj niczego poza zatwierdzonym zakresem.

Nie zakładaj, że te komendy istnieją jako aliasy lub skrypty. Sprawdź ich definicje i sposób działania przed użyciem. Konfiguracja wdrożenia jest per projekt, nie globalna.

## Git
- Nie twórz commitów ani pushy bez polecenia użytkownika.
- Opis commita zaczynaj od modułu w nawiasach kwadratowych, np. `[wta_v2] Opis zmiany`.
- Nie dodawaj informacji o AI ani `Co-Authored-By`.
- `main` jest gałęzią produkcyjną, jeśli konfiguracja projektu nie stanowi inaczej.
- Nigdy nie wykonuj force-push na `main`. Cofanie zmian wykonuj przez `git revert`, po zatwierdzeniu.
- Nie wykonuj `git reset --hard`, `git clean -fd` ani innych destrukcyjnych poleceń bez zgody.

## SSH, serwery i operacje zdalne
- Przed połączeniem ustal host/alias i grupę środowiska z konfiguracji projektu.
- Nie wyświetlaj ani nie kopiuj kluczy prywatnych, haseł, tokenów i zawartości plików sekretów.
- Przed restartem usług, zmianą konfiguracji, zmianą uprawnień, operacją na plikach lub bazie pokaż dokładne polecenie i wymagaj zgody.
- Dla usuwania zawsze pokaż listę elementów, ścieżki bez niejednoznaczności i przewidywany zakres.
- Nie wykonuj poleceń z niezweryfikowanymi zmiennymi, wildcardami lub ścieżkami mogącymi rozszerzyć zakres poza zatwierdzony cel.

## Bazy danych i migracje
- Migracje mogą być wykonywane przez plik SQL, SSH, CLI aplikacji lub narzędzie administracyjne — wybierz mechanizm zgodny z projektem.
- Nie uruchamiaj migracji ani poleceń zmieniających dane/schemat bez wcześniejszego przedstawienia dokładnej treści polecenia, bazy, środowiska, zakresu i ryzyka oraz uzyskania zgody.
- Nie uruchamiaj migracji automatycznie w CI/CD.
- Nie wykonuj automatycznego rollbacku ani naprawy bez osobnej zgody.
- Po wykonaniu sprawdź wynik i stan końcowy; nie deklaruj sukcesu bez weryfikacji.

## Bezpieczeństwo i dane
- Nigdy nie umieszczaj haseł, tokenów, kluczy API ani danych uwierzytelniających w repozytorium.
- Sekrety przechowuj poza Gitem, zgodnie z konfiguracją projektu.
- Środowisko testowe z kopią danych nie może wysyłać maili, SMS-ów ani wywoływać systemów klienta.
- Nie zmieniaj wartości wysyłanych do zewnętrznego klienta bez wyraźnego polecenia.
- Moduł czasu pracy traktuj jako krytyczny: zmieniaj go na końcu, minimalnie, osobno i po teście.
- Traktuj dane wejściowe jako niezaufane; uwzględniaj SQL Injection, XSS, CSRF, IDOR, path traversal, command injection i bezpieczeństwo sesji.

## Kod i narzędzia
- Stosuj konwencje projektu. Domyślnie: PHP 8+, PDO i prepared statements dla MariaDB/MySQL; istniejący mechanizm dla SQL Server; vanilla JavaScript; Bootstrap 5.
- Nie dodawaj jQuery, chyba że wymaga go istniejąca biblioteka, np. DataTables.
- Korzystaj z centralnego rejestru bibliotek i wspólnych komponentów/CSS projektu.
- Używaj UTF-8 i `utf8mb4`.
- Zmiany schematu i danych wymagają zgody niezależnie od sposobu wykonania.

## Testy i raportowanie
- Łącz niezależne, bezpieczne odczyty/diagnostykę w jedno wywołanie, jeśli nie utrudnia to kontroli.
- Przed oddaniem uruchom dostępne testy, sprawdź składnię PHP/JS i lokalny widok/zrzuty ekranu, jeśli środowisko na to pozwala.
- Po wdrożeniu sprawdź wersję na serwerze i logi błędów.
- Wyraźnie odróżniaj testy wykonane od niewykonanych i wyniki potwierdzone od przypuszczeń.

## Koniec sesji
- Na wyraźne polecenie użytkownika uruchom skill `/koniec-sesji`.
- Aktualizuj `_KONTEKST.md` w katalogu właściwego projektu i przygotuj prompt wznowieniowy.
- Nigdy nie zapisuj kontekstu projektu w globalnym repozytorium konfiguracji.
