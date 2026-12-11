---
name: project-bootstrap
description: Przygotowuje srodowisko nowego lub istniejacego projektu na podstawie stosu technologicznego i manifestow, bez nieuzgodnionych zmian systemowych.
---
# Project Bootstrap

1. Rozpoznaj jezyki, frameworki, wersje runtime, strukture repozytorium i instrukcje.
2. Sprawdz manifesty i lockfile: composer.json/lock, package.json i lockfile, pyproject.toml, requirements.txt, Dockerfile i CI.
3. Porownaj wymagania z wykrytym srodowiskiem. Nie instaluj niczego przed ustaleniem brakow.
4. Rozdziel zaleznosci lokalne projektu, narzedzia globalne/systemowe oraz uslugi i konfiguracje zewnetrzna.
5. Pokaz dokladne polecenia, katalog roboczy, przewidywane pliki/zmiany i ryzyko.
6. Zaleznosci lokalne instaluj deterministycznie z lockfile (composer install, npm ci, Python venv); nie wykonuj composer update ani aktualizacji lockfile bez polecenia.
7. Instalacje systemowe/globalne, uslugi, konfiguracja, bazy, sekrety i uprawnienia wymagaja osobnej jednoznacznej zgody.
8. Po przygotowaniu uruchom dostepne kontrole i raportuj dokladnie, co wykonano.

Nie tworz sekretow ani nie umieszczaj ich w repozytorium. Nie kopiuj danych produkcyjnych do TEST bez zgody. Nie wlaczaj wysylki maili/SMS ani integracji klienta w srodowisku testowym. Nie usuwaj istniejacych bibliotek, plikow ani konfiguracji podczas bootstrapu.
