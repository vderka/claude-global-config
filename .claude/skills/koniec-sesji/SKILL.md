---
name: koniec-sesji
description: Zamyka biezaca sesje Claude Code: aktualizuje plik _KONTEKST.md we wlasciwym projekcie, porzadkuje priorytety i otwarte zadania oraz przygotowuje prompt wznowieniowy. Uruchamiaj recznie na koncu pracy poleceniem /koniec-sesji.
argument-hint: "[projekt] | [cel nastepnej sesji]"
disable-model-invocation: true
---

# Koniec sesji

Zapisz trwaly, zwiezly stan pracy, aby kolejna sesja mogla kontynuowac bez odtwarzania ustalen. Glownym artefaktem jest jeden plik `_KONTEKST.md` w katalogu kazdego projektu.

## Zasady bezpieczenstwa i jakosci

- Skill uruchamia uzytkownik. Nie uruchamiaj go samodzielnie ani nie zapisuj kontekstu bez wyraznego polecenia.
- Aktualizuj plik bezposrednio, ale przed edycja przeczytaj jego aktualna tresc. Nie zastepuj go pustym szablonem, jesli juz zawiera informacje.
- Zachowuj tylko aktualne, uzyteczne informacje. Usuwaj nieaktualne priorytety i sprzeczne ustalenia; nie tworz historii sesji ani duplikatow.
- Nie zapisuj hasel, tokenow, kluczy API, danych uwierzytelniajacych ani zbednych danych osobowych. W razie potrzeby zapisz wylacznie lokalizacje sekretu, np. "token znajduje sie w .env".
- Nie usuwaj ani nie przenos starych plikow kontekstowych bez osobnej zgody uzytkownika.
- Nie wykonuj `git add`, `git commit`, `git push`, `git reset`, `git checkout` ani innych operacji zmieniajacych historie lub zdalne repozytorium. Synchronizacja jest opisana nizej; decyzje o commicie i pushu podejmuje uzytkownik.
- Nie twierdz, ze plik zostal zapisany lub skopiowany do schowka, dopoki nie zweryfikujesz wyniku.

## 1. Ustal projekt lub projekty

Ustal biezaca date i katalog roboczy. Nastepnie okresl, ktorego projektu dotyczyla sesja:

1. Argument podany po `/koniec-sesji`.
2. Katalogi i pliki projektu faktycznie uzywane lub zmieniane w tej sesji.
3. Kontekst rozmowy dopasowany do istniejacego katalogu projektu.

Jesli nadal istnieje kilka realnych mozliwosci, zadaj jedno krotkie pytanie i wymien kandydatow. Nie zgaduj. Nie tworz nowego katalogu projektu tylko po to, aby umiescic w nim notatke.

Jesli sesja dotyczyla kilku projektow, aktualizuj osobny `_KONTEKST.md` w kazdym z nich. Nie lacz kontekstow roznych projektow.

## 2. Zlokalizuj plik

Dla kazdego projektu:

- Jesli istnieje `_KONTEKST.md` w katalogu glownym projektu - odczytaj i zaktualizuj go.
- Jesli go nie ma, ale istnieje `STATUS.md`, `kontekst.md` lub inna notatka przekazania - odczytaj ja i przenies do nowego `_KONTEKST.md` tylko informacje nadal aktualne. Stary plik pozostaw; ewentualne usuniecie zaproponuj osobno.
- Jesli nie ma zadnego pliku kontekstu - utworz `_KONTEKST.md` wedlug szablonu ponizej.
- Nie traktuj `README.md` opisujacego instalacje lub architekture jako notatki sesyjnej i nie zastepuj go.

## 3. Zaktualizuj zawartosc

Na poczatku pliku umiesc date aktualizacji oraz priorytety nastepnej sesji. Zachowaj nastepujace sekcje:

### Priorytety nastepnej sesji
Wypisz 1-5 konkretnych krokow. Pierwszy krok ma mowic dokladnie, co zrobic po wznowieniu. Jesli zadanie pozostalo niedokonczone, kontynuacja tego zadania ma pierwszenstwo. Nie wpisuj ogolnikow typu "kontynuowac prace".

### Stan obecny
Opisz krotko, co dziala, co zostalo wykonane i jaki jest rzeczywisty stan projektu. Oddziel fakty potwierdzone od rzeczy jeszcze niesprawdzonych.

### Decyzje i ustalenia
Zapisz trwale decyzje wraz z krotkim uzasadnieniem. Usun decyzje, ktore zostaly jawnie zmienione.

### Parametry, sciezki i pulapki
Zachowaj tylko informacje potrzebne do kontynuacji: wazne sciezki, komendy, nazwy uslug, zaleznosci i znane problemy. Bez sekretow.

### Otwarte
Wypisz nierozwiazane problemy, brakujace informacje, decyzje do podjecia i zaleznosci od innych osob. Usun pozycje zamkniete.

### Cel projektu
Zachowaj 1-3 zdania okreslajace, po co projekt istnieje i jaki jest oczekiwany rezultat.

Nie dopisuj sekcji, ktore nie wnosza informacji. Nie wymyslaj statusow, wynikow testow, dat ani decyzji. Jesli czegos nie wiadomo, oznacz to jako niezweryfikowane.

## 4. Obsluga Git i synchronizacja miedzy komputerami

Jezeli projekt znajduje sie w repozytorium Git:

1. Sprawdz `git status --short` i ustal, czy `_KONTEKST.md` jest sledzony, niesledzony lub ignorowany.
2. Nie nadpisuj cudzych zmian i nie zmieniaj ustawien repozytorium.
3. Jezeli plik jest ignorowany, poinformuj o tym. Nie modyfikuj automatycznie `.gitignore`.
4. Jesli plik nie jest ignorowany, wyjasnij, ze aby synchronizowac kontekst miedzy komputerami, uzytkownik powinien dodac go do repozytorium i zatwierdzic razem z innymi zmianami, o ile polityka projektu na to pozwala.
5. Nigdy nie wykonuj commita ani pushu bez osobnego, jednoznacznego polecenia uzytkownika.

Jesli projekt nie jest repozytorium Git, poinformuj, ze plik pozostaje lokalny i nie zsynchronizuje sie automatycznie. Nie wysylaj go do globalnego repozytorium konfiguracji Claude - kontekst nalezy do repozytorium danego projektu.

## 5. Raport zmian

Po zapisie podaj:
- pelna sciezke kazdego zaktualizowanego pliku;
- krotko, co zostalo dodane, zmienione i usuniete;
- pierwszy priorytet nastepnej sesji;
- stan Git: sledzony / niesledzony / ignorowany / poza Git;
- ewentualne ograniczenia lub informacje, ktorych nie udalo sie zweryfikowac.

## 6. Przygotuj prompt wznowieniowy

Utworz krotki prompt zawierajacy nazwe projektu, sciezke do `_KONTEKST.md` i konkretny pierwszy krok. Nie kopiuj calej notatki do promptu - kolejna sesja ma ja odczytac.

Pokaz prompt w bloku kodu. Sprobuj skopiowac go do schowka, dobierajac polecenie do srodowiska:

| Srodowisko | Kopiowanie | Weryfikacja |
|---|---|---|
| macOS | `pbcopy < plik` | `pbpaste` |
| Windows PowerShell | `Get-Content -Raw plik | Set-Clipboard` | `Get-Clipboard` |
| Windows Git Bash | `clip < plik` | `powershell -NoProfile -Command Get-Clipboard` |
| Linux X11 | `xclip -selection clipboard < plik` | `xclip -selection clipboard -o` |
| Linux Wayland | `wl-copy < plik` | `wl-paste` |

Uzyj pliku tymczasowego poza repozytorium projektu i usun go po zweryfikowanym skopiowaniu. Jesli narzedzie schowka nie jest dostepne albo srodowisko nie udostepnia schowka, nie instaluj pakietow bez zgody. Powiedz wprost, ze kopiowanie sie nie udalo, i pozostaw prompt widoczny w czacie.

Na koniec poinstruuj uzytkownika: rozpoczac nowa sesje lub uzyc `/clear`, a nastepnie wkleic prompt. Nie uruchamiaj `/clear` samodzielnie.

## Szablon `_KONTEKST.md`

```markdown
# <Nazwa projektu> - kontekst

> Aktualizacja: <RRRR-MM-DD>

## Priorytety nastepnej sesji

1. <konkretny pierwszy krok>
2. <kolejny krok>

## Stan obecny

<Co zostalo wykonane, co dziala, co wymaga sprawdzenia.>

## Decyzje i ustalenia

- **<decyzja>** - <krotkie uzasadnienie>.

## Parametry, sciezki i pulapki

- <wazna informacja, bez sekretow>

## Otwarte

- <nierozwiazany temat / zaleznosc>

## Cel projektu

<1-3 zdania.>
```
