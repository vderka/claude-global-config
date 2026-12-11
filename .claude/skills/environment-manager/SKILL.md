---
name: environment-manager
description: Audytuje lokalne środowisko programistyczne: system, PHP, MariaDB/MySQL, Composer, Node.js/npm, Python, rozszerzenia, pakiety i usługi. Proponuje porządki bez nieuzgodnionych zmian.
---
# Environment Manager

## Cel
Najpierw zbierz wiarygodny, tylko-odczytowy obraz środowiska. Dopiero potem proponuj aktualizacje, instalacje lub usuwanie. Nie zakładaj, że coś jest zbędne tylko dlatego, że jest stare albo nieużywane w bieżącym projekcie.

## Audyt systemu i narzędzi
Ustal system, dystrybucję i wersję, architekturę, powłokę, katalog projektu i dostępne menedżery pakietów. Wykryj wersje PHP, Composer, MariaDB/MySQL, Node.js/npm, Python, Git, curl, unzip i narzędzi wymaganych przez projekt. Dla PHP sprawdź konfigurację CLI i moduły. Dla baz odczytaj wersję serwera/klienta i status usług. Nie wyświetlaj sekretów ani pełnych zmiennych środowiskowych.

## Pakiety i usługi
Używaj wyłącznie poleceń odczytowych, np. dpkg-query, apt list --installed, systemctl list-unit-files i systemctl --type=service --state=running. Na Windows użyj odczytowych poleceń PowerShell i dostępnych menedżerów pakietów. Nie uruchamiaj apt update/upgrade/autoremove/purge, winget upgrade, choco upgrade ani instalatorów w trakcie audytu.

## Wymagania projektu
Sprawdź, jeśli istnieją, composer.json/lock, package.json/lock, .nvmrc, pyproject.toml, requirements.txt, Dockerfile i dokumentację. Rozróżnij zależności projektu od globalnych pakietów systemowych.

## Raport
Przedstaw system, wersje narzędzi, rozszerzenia PHP, usługi bazodanowe, zależności projektu, konflikty i braki. Rekomendacje podziel na: pozostawić, aktualizować, rozważyć usunięcie, wymaga wyjaśnienia. Każdą uzasadnij. Nie określaj pakietu jako zbędnego bez sprawdzenia zależności innych projektów.

## Zasady zmian
- Audyt domyślnie tylko do odczytu.
- Instalowanie, aktualizowanie lub usuwanie pakietów systemowych, usług, interpreterów, rozszerzeń globalnych i narzędzi wymaga pokazania dokładnych poleceń, zakresu, skutków i ryzyka oraz jednorazowej zgody.
- Zależności lokalne projektu mogą być przygotowane na podstawie lockfile (composer install, npm ci, Python venv), po przedstawieniu polecenia. Nie zmieniaj globalnego środowiska.
- Nie wykonuj autoremove, purge, masowego czyszczenia cache ani usuwania.
- Nie usuwaj bibliotek tylko dlatego, że nie są używane w jednym projekcie.
- Po zatwierdzonej zmianie sprawdź wynik. Nie wykonuj kolejnych napraw bez zgody.
