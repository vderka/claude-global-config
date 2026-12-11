---
name: project-bootstrap
description: Przygotowuje środowisko nowego lub istniejącego projektu na podstawie stosu technologicznego i manifestów, bez nieuzgodnionych zmian systemowych.
---
# Project Bootstrap

1. Rozpoznaj języki, frameworki, wersje runtime, strukturę repozytorium i instrukcje.
2. Sprawdź manifesty i lockfile: composer.json/lock, package.json i lockfile, pyproject.toml, requirements.txt, Dockerfile i CI.
3. Porównaj wymagania z wykrytym środowiskiem. Nie instaluj niczego przed ustaleniem braków.
4. Rozdziel zależności lokalne projektu, narzędzia globalne/systemowe oraz usługi i konfigurację zewnętrzną.
5. Pokaż dokładne polecenia, katalog roboczy, przewidywane pliki/zmiany i ryzyko.
6. Zależności lokalne instaluj deterministycznie z lockfile (composer install, npm ci, Python venv); nie wykonuj composer update ani aktualizacji lockfile bez polecenia.
7. Instalacje systemowe/globalne, usługi, konfiguracja, bazy, sekrety i uprawnienia wymagają osobnej jednoznacznej zgody.
8. Po przygotowaniu uruchom dostępne kontrole i raportuj dokładnie, co wykonano.

Nie twórz sekretów ani nie umieszczaj ich w repozytorium. Nie kopiuj danych produkcyjnych do TEST bez zgody. Nie włączaj wysyłki maili/SMS ani integracji klienta w środowisku testowym. Nie usuwaj istniejących bibliotek, plików ani konfiguracji podczas bootstrapu.
