# Skrypty do tłumaczenia zaznaczonego tekstu

Skrypty pobierają zaznaczony tekst ze schowka wyboru X11 (typowe zaznaczenie
myszą), tłumaczą go przez darmowy, w pewnych limitach, endpoint API DeepL i
wyświetlają wynik w oknie. Wynik jest jednocześnie kopiowany do głównego
schowka, więc można go wkleić skrótem **Ctrl+V**.

## Dostępne skrypty

| Skrypt | Język wynikowy | Zastosowanie i szczegóły |
| --- | --- | --- |
| [`deepl-tlumacz-pl.sh`](deepl-tlumacz-pl.sh) | Polski (`PL`) | Tłumaczy zaznaczony tekst na polski. |
| [`deepl-translate-en.sh`](deepl-translate-en.sh) | Angielski amerykański (`EN-US`) | Tłumaczy zaznaczony tekst na amerykański angielski. |
| [`deepl-translate-both.sh`](deepl-translate-both.sh) | Polski lub angielski amerykański | Najpierw sprawdza, czy tekst nie jest już polski. Jeśli DeepL wykryje język polski, tłumaczy tekst na `EN-US`; w przeciwnym razie tłumaczy go na polski. Używa wyższego formalnego rejestru (`formality=more`) i kontekstu typowego dla formalnych prac naukowych. |

Każdy skrypt:

- pobiera tekst ze zaznaczenia X11 przez `xclip`;
- usuwa twarde łamanie wiersza po myślniku i zamienia pozostałe nowe wiersze
  na spacje;
- wysyła tekst do `api-free.deepl.com/v2/translate`;
- odczytuje wynik JSON przez `jq`;
- kopiuje tłumaczenie do schowka przez `xclip`;
- prezentuje wynik w oknie `zenity`.

## Wymagania

Wymagane są:

- konto DeepL i klucz API Free;
- Linux ze środowiskiem X11;
- polecenia `curl`, `jq`, `xclip` i `zenity`.

W Debianie/Ubuntu potrzebne pakiety można zainstalować przykładowo poleceniami:

```bash
sudo apt install curl jq xclip zenity
```

## Konfiguracja klucza API

Zarejestruj się w DeepL, utwórz klucz API Free i ustaw go jako zmienną
środowiskową `DEEPL_API_KEY`. Przykładowo:

```bash
echo 'export DEEPL_API_KEY="twój-klucz-api"' >> ~/.profile
source ~/.profile
```

Następnie nadaj skryptom uprawnienie do uruchamiania:

```bash
chmod +x Translators/*.sh
```

## Uruchamianie

Zaznacz tekst, a następnie uruchom jeden ze skryptów:

```bash
./Translators/deepl-tlumacz-pl.sh
./Translators/deepl-translate-en.sh
./Translators/deepl-translate-both.sh
```

Skrypty można przypisać do skrótów klawiszowych, na przykład
**CTRL-ALT-T**, dzięki czemu nie muszą otwierać terminala.
