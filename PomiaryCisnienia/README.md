# Pomiar ciśnienia ze zdjęć

Skrypty w katalogu [`PomiaryCisnienia`](PomiaryCisnienia/) przetwarzają zdjęcia ciśnieniomierza.
Najlepiej fotografować ciśnieniomierz w trybie "dokumentu". Skrypt oczekuje że nazwa każdego zdjęcia zaczyna się od IMG_ potem jest data i czas w formacie RRRRMMDD_GGmm. Dalsza część nazwy będzie ignorowana.
Skrypt analizuje zdjęcia za pomoca AI Google, trzeba więc postarać się o API KEY.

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
