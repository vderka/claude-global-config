---
name: environment-manager
description: Audytuje lokalne srodowisko programistyczne: system, PHP, MariaDB/MySQL, Composer, Node.js/npm, Python, rozszerzenia, pakiety i uslugi. Proponuje porzadki bez nieuzgodnionych zmian.
---
# Environment Manager

## Cel
Najpierw zbierz wiarygodny, tylko-odczytowy obraz srodowiska. Dopiero potem proponuj aktualizacje, instalacje lub usuwanie. Nie zakladaj, ze cos jest zbedne tylko dlatego, ze jest stare albo nieuzywane w biezacym projekcie.

## Audyt systemu i narzedzi
Ustal system, dystrybucje i wersje, architekture, powloke, katalog projektu i dostepne menedzery pakietow. Wykryj wersje PHP, Composer, MariaDB/MySQL, Node.js/npm, Python, Git, curl, unzip i narzedzi wymaganych przez projekt. Dla PHP sprawdz konfiguracje CLI i moduly. Dla baz odczytaj wersje serwera/klienta i status uslug. Nie wyswietlaj sekretow ani pelnych zmiennych srodowiskowych.

## Pakiety i uslugi
Uzywaj wylacznie polecen odczytowych, np. dpkg-query, apt list --installed, systemctl list-unit-files i systemctl --type=service --state=running. Na Windows uzyj odczytowych polecen PowerShell i dostepnych menedzerow pakietow. Nie uruchamiaj apt update/upgrade/autoremove/purge, winget upgrade, choco upgrade ani instalatorow w trakcie audytu.

## Wymagania projektu
Sprawdz, jesli istnieja, composer.json/lock, package.json/lock, .nvmrc, pyproject.toml, requirements.txt, Dockerfile i dokumentacje. Rozroznij zaleznosci projektu od globalnych pakietow systemowych.

## Raport
Przedstaw system, wersje narzedzi, rozszerzenia PHP, uslugi bazodanowe, zaleznosci projektu, konflikty i braki. Rekomendacje podziel na: pozostawic, aktualizowac, rozwazyc usuniecie, wymaga wyjasnienia. Kazda uzasadnij. Nie okreslaj pakietu jako zbednego bez sprawdzenia zaleznosci innych projektow.

## Zasady zmian
- Audyt domyslnie tylko do odczytu.
- Instalowanie, aktualizowanie lub usuwanie pakietow systemowych, uslug, interpreterow, rozszerzen globalnych i narzedzi wymaga pokazania dokladnych polecen, zakresu, skutkow i ryzyka oraz jednorazowej zgody.
- Zaleznosci lokalne projektu moga byc przygotowane na podstawie lockfile (composer install, npm ci, Python venv), po przedstawieniu polecenia. Nie zmieniaj globalnego srodowiska.
- Nie wykonuj autoremove, purge, masowego czyszczenia cache ani usuwania.
- Nie usuwaj bibliotek tylko dlatego, ze nie sa uzywane w jednym projekcie.
- Po zatwierdzonej zmianie sprawdz wynik. Nie wykonuj kolejnych napraw bez zgody.
