---
name: test-runner
description: Rozpoznaje strukturę testów projektu, dobiera polecenia dla PHP, JavaScript/Node.js i Python, uruchamia bezpieczne testy i raportuje wyniki.
---
# Test Runner

## Rozpoznanie
Sprawdź instrukcje projektu i pliki: composer.json/lock, phpunit.xml, pest.php, package.json i lockfile, pyproject.toml, pytest.ini, tox.ini, Makefile, README i CI. Odczytaj definicje skryptów przed uruchomieniem. Nie zakładaj, że narzędzia istnieją.

## Plan
Przedstaw polecenie, katalog roboczy, zakres i możliwe skutki uboczne. Preferuj testy jednostkowe i statyczne. Używaj istniejących narzędzi projektu: php -l, composer test, vendor/bin/phpunit, vendor/bin/pest, npm test, npm run lint, pytest — tylko jeśli potwierdzisz ich dostępność i konfigurację.

## Bezpieczeństwo
- Nie uruchamiaj testów integracyjnych, migracji, seedów, resetów fixture, E2E ani skryptów wysyłających wiadomości lub wywołujących API klienta bez sprawdzenia konfiguracji i uzyskania zgody.
- Środowisko testowe z kopią danych produkcyjnych nie może wysyłać maili/SMS ani wywoływać systemów klienta.
- Nie uruchamiaj testów na produkcji.
- Nie wykonuj composer update, npm install ani aktualizacji pakietów jako domyślnego kroku. Preferuj lockfile i deterministyczne instalacje (composer install, npm ci) po przedstawieniu polecenia.
- Nie naprawiaj automatycznie błędów ani nie zmieniaj kodu, żeby test przeszedł.

## Wynik
Raportuj dokładne polecenia faktycznie uruchomione, status, liczbę testów (jeśli dostępna), najważniejsze błędy i pominięte testy. Oddziel wynik potwierdzony od przypuszczeń. Jeśli testów nie uruchomiono, wyjaśnij dlaczego.
