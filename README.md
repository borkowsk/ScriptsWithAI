# ScriptsWithAI

Zbiór prostych skryptów korzystających z Google Apps Script i Gemini API.

## Numerowanie akapitów w Google Docs

Katalog [`NumerujAkapity`](NumerujAkapity/) zawiera skrypt Google Apps Script oraz panel boczny:

- numeruje zwykłe, niepuste akapity jako `(1)`, `(2)` itd.;
- pomija nagłówki, listy i puste akapity;
- usuwa dodane prefiksy;
- może automatycznie sprawdzać dokument co minutę i odświeżać numerację;
- działa na osobnym stanie dla każdego dokumentu.

Kod serwera i panel instalujemy jako projekt Apps Script przypisany do dokumentu. Szczegółowa instrukcja oraz schemat użycia przez `clasp` znajdują się w [`NumerujAkapity/README.md`](NumerujAkapity/README.md).

## Pomiar ciśnienia ze zdjęć

Katalog [`PomiaryCisnienia`](PomiaryCisnienia/) przetwarza zdjęcia ciśnieniomierza i tworzy wykres wyników.

### Odczyt zdjęć

`czytaj_dane.sh` wysyła obrazy do Gemini API, odczytuje skurczowe, rozkurczowe i tętno, a następnie zapisuje posortowane dane do `pomiary_cisnienia.tsv`.

Wymagane: `bash`, `curl`, `jq` oraz zmienna `GEMINI_API_KEY`.

```bash
export GEMINI_API_KEY="twoj-klucz"
cd PomiaryCisnienia
./czytaj_dane.sh 'IMG_20261228*.jpg'
```

Nazwy plików powinny zaczynać się od `IMG_RRRRMMDD_GGMM`, np. `IMG_20261228_0830.jpg`. Czas i data pochodzą z nazwy pliku, a nie z metadanych zdjęcia.

### Wykres

Plik `cisnienia2.gp` generuje PNG na podstawie dowolnego pliku TSV:

```bash
gnuplot -c cisnienia2.gp pomiary_cisnienia.tsv
# wynik: pomiary_cisnienia.png
```

Alternatywny skrypt `cisnienia.gp` korzysta ze stałej nazwy `pomiary_cisnienia.tsv` i zapisuje wykres jako `wykres_cisnienia.png`:

```bash
gnuplot cisnienia.gp
```

Wymagane: `gnuplot` z terminalem `pngcairo`.
