#!/bin/bash
TEXT=$(xclip -o -selection primary | sed ':a;N;$!ba;s/-\r\?\n//g;s/\r\?\n/ /g')
#TEXT=$(wl-paste -p | tr '\n' ' ')

API_KEY="$DEEPL_API_KEY"
CONTEXT="Academic scientific research paper. Formal scholarly terminology."

RESPONSE=$(curl -s -X POST "https://api-free.deepl.com/v2/translate" \
  -H "Authorization: DeepL-Auth-Key $API_KEY" \
  --data-urlencode "text=$TEXT" \
  --data-urlencode "context=$CONTEXT" \
  -d "formality=more" \
  -d "target_lang=PL")

DETECTED=$(echo "$RESPONSE" | jq -r '.translations[0].detected_source_language')

if [ "$DETECTED" = "PL" ]; then
  RESPONSE=$(curl -s -X POST "https://api-free.deepl.com/v2/translate" \
    -H "Authorization: DeepL-Auth-Key $API_KEY" \
    --data-urlencode "text=$TEXT" \
    --data-urlencode "context=$CONTEXT" \
    -d "target_lang=EN-US")
fi

TRANSLATED=$(echo "$RESPONSE" | jq -r '.translations[0].text')
echo -n "$TRANSLATED" | xclip -selection clipboard

echo "$TRANSLATED" | zenity --text-info \
  --title="DeepL ($DETECTED)" \
  --width=550 \
  --height=350 \
  --font="Sans 11"
