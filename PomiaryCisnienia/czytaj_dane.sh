#!/bin/bash

if [ -z "$1" ]; then
    echo "Użycie: $0 '<maska_plikow>'" >&2
    echo "Przykład: $0 'IMG_202612*.*'" >&2
    exit 1
fi

if [ -z "$GEMINI_API_KEY" ]; then
  echo "Błąd: Brak zdefiniowanej zmiennej GEMINI_API_KEY." >&2
  exit 1
fi

export GEMINI_API_KEY="${GEMINI_API_KEY:-TWOJ_KLUCZ_API}"
MODEL="gemini-3.5-flash-lite"
API_URL="https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent"
OUTPUT_TSV="pomiary_cisnienia.tsv"
TMP_TSV=$(mktemp)
TMP_B64=$(mktemp)

# Sprzątanie plików tymczasowych przy wyjściu
trap 'rm -f "$TMP_TSV" "$TMP_B64"' EXIT

for img in $1; do
    [ -e "$img" ] || continue

    FILENAME=$(basename "$img")
    if [[ "$FILENAME" =~ ^IMG_([0-9]{4})([0-9]{2})([0-9]{2})_([0-9]{2})([0-9]{2}) ]]; then
        DATA="${BASH_REMATCH[1]}-${BASH_REMATCH[2]}-${BASH_REMATCH[3]}"
        CZAS="${BASH_REMATCH[4]}:${BASH_REMATCH[5]}"
    else
        echo "Pominięto (niezgodny format nazwy): $FILENAME" >&2
        continue
    fi

    EXT="${FILENAME##*.}"
    case "${EXT,,}" in
        jpg|jpeg) MIME_TYPE="image/jpeg" ;;
        png)      MIME_TYPE="image/png" ;;
        webp)     MIME_TYPE="image/webp" ;;
        *)        echo "Pominięto nieobsługiwany format: $FILENAME" >&2; continue ;;
    esac

    echo "Przetwarzam: $FILENAME ($DATA $CZAS) [$MIME_TYPE]..."

    # Zapis base64 bezpośrednio do pliku tymczasowego (omija limit ARG_MAX)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        base64 -i "$img" | tr -d '\n' > "$TMP_B64"
    else
        base64 -w 0 "$img" > "$TMP_B64"
    fi

    # Użycie --rawfile b64 "$TMP_B64" zamiast --arg
    RESPONSE=$(jq -n --rawfile b64 "$TMP_B64" --arg mime "$MIME_TYPE" '{
      "contents": [{
        "parts": [
          {
            "text": "Odczytaj trzy główne wartości z ekranu ciśnieniomierza (wyświetlacz segmentowy/LCD). Od góry do dołu: 1. skurczowe (SYS, zwykle 100-200), 2. rozkurczowe (DIA, zwykle 50-100), 3. tętno (PUL/PULSE, zwykle 50-150). Zignoruj zegar na ekranie urządzenia, ikony i jednostki mmHg. Jeśli danej liczby nie da się odczytać, zwróć null."
          },
          {
            "inline_data": {
              "mime_type": $mime,
              "data": $b64
            }
          }
        ]
      }],
      "generationConfig": {
        "temperature": 0.0,
        "response_mime_type": "application/json",
        "response_schema": {
          "type": "object",
          "properties": {
            "skurczowe": { "type": "integer", "nullable": true },
            "rozkurczowe": { "type": "integer", "nullable": true },
            "tetno": { "type": "integer", "nullable": true }
          },
          "required": ["skurczowe", "rozkurczowe", "tetno"]
        }
      }
    }' | curl -s -X POST "$API_URL" \
      -H "x-goog-api-key: $GEMINI_API_KEY" \
      -H "Content-Type: application/json" \
      --data-binary @-)

    ROW=$(echo "$RESPONSE" | jq -r '.candidates[0].content.parts[0].text | fromjson | [.skurczowe, .rozkurczowe, .tetno] | @tsv' 2>/dev/null)

    if [ -n "$ROW" ]; then
        printf "%s\t%s\t%s\t%s\n" "$DATA" "$CZAS" "$ROW" "$FILENAME" >> "$TMP_TSV"
    else
        echo "Błąd API przy pliku $FILENAME:" >&2
        echo "$RESPONSE" >&2
        echo $FILENAME >> errors_file.txt
    fi

    sleep 2
done

printf "data\tgodzina\tskurczowe\trozkurczowe\ttetno\tplik\n" > "$OUTPUT_TSV"
sort -k1,1 -k2,2 "$TMP_TSV" >> "$OUTPUT_TSV"

echo "Zakończono. Wyniki zapisano w pliku: $OUTPUT_TSV"

