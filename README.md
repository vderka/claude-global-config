# Claude Code — global skills

Prywatne repozytorium z globalnymi skillami Claude Code. Instalator kopiuje katalogi skillów do `~/.claude/skills/` (lub do `CLAUDE_CONFIG_DIR/skills/`).

## Dostępny skill

- `koniec-sesji` — aktualizuje plik `_KONTEKST.md` w katalogu projektu, porządkuje priorytety i przygotowuje prompt wznowieniowy. Nie wykonuje automatycznie commita ani pushu.

## Instalacja

### Linux / macOS / WSL

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh update.sh
./install.sh
```

### Windows PowerShell

```powershell
git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
cd "$HOME\claude-global-config"
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
```

## Użycie

W katalogu projektu, w końcowej fazie pracy, uruchom:

```text
/koniec-sesji
```

Możesz doprecyzować projekt i cel kolejnej sesji:

```text
/koniec-sesji projekt-klienta | dokończyć integrację API i uruchomić testy
```

Skill zapisuje lub aktualizuje `_KONTEKST.md` w katalogu głównym każdego projektu, którego dotyczyła sesja. Jeśli sesja obejmowała kilka projektów, tworzy/aktualizuje osobny plik w każdym z nich. Gdy nie potrafi jednoznacznie ustalić projektu, powinien zapytać zamiast zgadywać.

Po zapisie sprawdza status Git i przygotowuje prompt wznowieniowy. Nie wykonuje `git add`, commita ani pushu. Aby przenosić kontekst między komputerami, commituj `_KONTEKST.md` do repozytorium danego projektu, o ile nie zawiera informacji, których nie wolno tam publikować.

## Aktualizacja

Linux / macOS / WSL:

```bash
./update.sh
```

Windows PowerShell:

```powershell
.\update.ps1
```

Aktualizacja wykonuje `git pull --ff-only`, a następnie ponownie instaluje skille.

## Uwagi

- Skill jest przeznaczony dla Claude Code. Używa frontmatter `disable-model-invocation: true`, aby Claude nie uruchamiał operacji zapisu samodzielnie.
- Nie zapisuj sekretów, tokenów, haseł ani kluczy API w `_KONTEKST.md`.
- Instalator wykonuje kopie zapasowe istniejących katalogów skillów przed ich zastąpieniem.
- Repozytorium pozostaje prywatne. Nie umieszczaj tu kontekstów poszczególnych projektów — te należą do ich własnych repozytoriów.
