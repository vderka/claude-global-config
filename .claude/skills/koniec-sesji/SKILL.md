---
name: koniec-sesji
description: Zamyka bieżącą sesję Claude Code: aktualizuje plik _KONTEKST.md we właściwym projekcie, porządkuje priorytety i otwarte zadania oraz przygotowuje prompt wznowieniowy. Uruchamiaj ręcznie na końcu pracy poleceniem /koniec-sesji.
argument-hint: "[projekt] | [cel następnej sesji]"
disable-model-invocation: true
---

# Koniec sesji

Zapisz trwały, zwięzły stan pracy, aby kolejna sesja mogła kontynuować bez odtwarzania ustaleń. Głównym artefaktem jest jeden plik `_KONTEKST.md` w katalogu każdego projektu.

## Zasady bezpieczeństwa i jakości

- Skill uruchamia użytkownik. Nie uruchamiaj go samodzielnie ani nie zapisuj kontekstu bez wyraźnego polecenia.
- Aktualizuj plik bezpośrednio, ale przed edycją przeczytaj jego aktualną treść. Nie zastępuj go pustym szablonem, jeśli już zawiera informacje.
- Zachowuj tylko aktualne, użyteczne informacje. Usuwaj nieaktualne priorytety i sprzeczne ustalenia; nie twórz historii sesji ani duplikatów.
- Nie zapisuj haseł, tokenów, kluczy API, danych uwierzytelniających ani zbędnych danych osobowych. W razie potrzeby zapisz wyłącznie lokalizację sekretu, np. „token znajduje się w .env”.
- Nie usuwaj ani nie przenoś starych plików kontekstowych bez osobnej zgody użytkownika.
- Nie wykonuj `git add`, `git commit`, `git push`, `git reset`, `git checkout` ani innych operacji zmieniających historię lub zdalne repozytorium. Synchronizacja jest opisana niżej; decyzję o commicie i pushu podejmuje użytkownik.
- Nie twierdź, że plik został zapisany lub skopiowany do schowka, dopóki nie zweryfikujesz wyniku.

## 1. Ustal projekt lub projekty

Ustal bieżącą datę i katalog roboczy. Następnie określ, którego projektu dotyczyła sesja:

1. Argument podany po `/koniec-sesji`.
2. Katalogi i pliki projektu faktycznie używane lub zmieniane w tej sesji.
3. Kontekst rozmowy dopasowany do istniejącego katalogu projektu.

Jeśli nadal istnieje kilka realnych możliwości, zadaj jedno krótkie pytanie i wymień kandydatów. Nie zgaduj. Nie twórz nowego katalogu projektu tylko po to, aby umieścić w nim notatkę.

Jeśli sesja dotyczyła kilku projektów, aktualizuj osobny `_KONTEKST.md` w każdym z nich. Nie łącz kontekstów różnych projektów.

## 2. Zlokalizuj plik

Dla każdego projektu:

- Jeśli istnieje `_KONTEKST.md` w katalogu głównym projektu — odczytaj i zaktualizuj go.
- Jeśli go nie ma, ale istnieje `STATUS.md`, `kontekst.md` lub inna notatka przekazania — odczytaj ją i przenieś do nowego `_KONTEKST.md` tylko informacje nadal aktualne. Stary plik pozostaw; ewentualne usunięcie zaproponuj osobno.
- Jeśli nie ma żadnego pliku kontekstu — utwórz `_KONTEKST.md` według szablonu poniżej.
- Nie traktuj `README.md` opisującego instalację lub architekturę jako notatki sesyjnej i nie zastępuj go.

## 3. Zaktualizuj zawartość

Na początku pliku umieść datę aktualizacji oraz priorytety następnej sesji. Zachowaj następujące sekcje:

### Priorytety następnej sesji
Wypisz 1–5 konkretnych kroków. Pierwszy krok ma mówić dokładnie, co zrobić po wznowieniu. Jeśli zadanie pozostało niedokończone, kontynuacja tego zadania ma pierwszeństwo. Nie wpisuj ogólników typu „kontynuować prace”.

### Stan obecny
Opisz krótko, co działa, co zostało wykonane i jaki jest rzeczywisty stan projektu. Oddziel fakty potwierdzone od rzeczy jeszcze niesprawdzonych.

### Decyzje i ustalenia
Zapisz trwałe decyzje wraz z krótkim uzasadnieniem. Usuń decyzje, które zostały jawnie zmienione.

### Parametry, ścieżki i pułapki
Zachowaj tylko informacje potrzebne do kontynuacji: ważne ścieżki, komendy, nazwy usług, zależności i znane problemy. Bez sekretów.

### Otwarte
Wypisz nierozwiązane problemy, brakujące informacje, decyzje do podjęcia i zależności od innych osób. Usuń pozycje zamknięte.

### Cel projektu
Zachowaj 1–3 zdania określające, po co projekt istnieje i jaki jest oczekiwany rezultat.

Nie dopisuj sekcji, które nie wnoszą informacji. Nie wymyślaj statusów, wyników testów, dat ani decyzji. Jeśli czegoś nie wiadomo, oznacz to jako niezweryfikowane.

## 4. Obsługa Git i synchronizacja między komputerami

Jeżeli projekt znajduje się w repozytorium Git:

1. Sprawdź `git status --short` i ustal, czy `_KONTEKST.md` jest śledzony, nieśledzony lub ignorowany.
2. Nie nadpisuj cudzych zmian i nie zmieniaj ustawień repozytorium.
3. Jeżeli plik jest ignorowany, poinformuj o tym. Nie modyfikuj automatycznie `.gitignore`.
4. Jeśli plik nie jest ignorowany, wyjaśnij, że aby synchronizować kontekst między komputerami, użytkownik powinien dodać go do repozytorium i zatwierdzić razem z innymi zmianami, o ile polityka projektu na to pozwala.
5. Nigdy nie wykonuj commita ani pushu bez osobnego, jednoznacznego polecenia użytkownika.

Jeśli projekt nie jest repozytorium Git, poinformuj, że plik pozostaje lokalny i nie zsynchronizuje się automatycznie. Nie wysyłaj go do globalnego repozytorium konfiguracji Claude — kontekst należy do repozytorium danego projektu.

## 5. Raport zmian

Po zapisie podaj:
- pełną ścieżkę każdego zaktualizowanego pliku;
- krótko, co zostało dodane, zmienione i usunięte;
- pierwszy priorytet następnej sesji;
- stan Git: śledzony / nieśledzony / ignorowany / poza Git;
- ewentualne ograniczenia lub informacje, których nie udało się zweryfikować.

## 6. Przygotuj prompt wznowieniowy

Utwórz krótki prompt zawierający nazwę projektu, ścieżkę do `_KONTEKST.md` i konkretny pierwszy krok. Nie kopiuj całej notatki do promptu — kolejna sesja ma ją odczytać.

Pokaż prompt w bloku kodu. Spróbuj skopiować go do schowka, dobierając polecenie do środowiska:

| Środowisko | Kopiowanie | Weryfikacja |
|---|---|---|
| macOS | `pbcopy < plik` | `pbpaste` |
| Windows PowerShell | `Get-Content -Raw plik | Set-Clipboard` | `Get-Clipboard` |
| Windows Git Bash | `clip < plik` | `powershell -NoProfile -Command Get-Clipboard` |
| Linux X11 | `xclip -selection clipboard < plik` | `xclip -selection clipboard -o` |
| Linux Wayland | `wl-copy < plik` | `wl-paste` |

Użyj pliku tymczasowego poza repozytorium projektu i usuń go po zweryfikowanym skopiowaniu. Jeśli narzędzie schowka nie jest dostępne albo środowisko nie udostępnia schowka, nie instaluj pakietów bez zgody. Powiedz wprost, że kopiowanie się nie udało, i pozostaw prompt widoczny w czacie.

Na koniec poinstruuj użytkownika: rozpocząć nową sesję lub użyć `/clear`, a następnie wkleić prompt. Nie uruchamiaj `/clear` samodzielnie.

## Szablon `_KONTEKST.md`

```markdown
# <Nazwa projektu> — kontekst

> Aktualizacja: <RRRR-MM-DD>

## Priorytety następnej sesji

1. <konkretny pierwszy krok>
2. <kolejny krok>

## Stan obecny

<Co zostało wykonane, co działa, co wymaga sprawdzenia.>

## Decyzje i ustalenia

- **<decyzja>** — <krótkie uzasadnienie>.

## Parametry, ścieżki i pułapki

- <ważna informacja, bez sekretów>

## Otwarte

- <nierozwiązany temat / zależność>

## Cel projektu

<1–3 zdania.>
```
