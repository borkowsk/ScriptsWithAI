#!/bin/bash
TEXT=$(xclip -o -selection primary | sed ':a;N;$!ba;s/-\r\?\n//g;s/\r\?\n/ /g')
#TEXT=$(wl-paste -p | tr '\n' ' ')

RESPONSE=$(curl -s -X POST "https://api-free.deepl.com/v2/translate" \
  -H "Authorization: DeepL-Auth-Key $DEEPL_API_KEY" \
  --data-urlencode "text=$TEXT" \
  -d "target_lang=EN-US")

TRANSLATED=$(echo "$RESPONSE" | jq -r '.translations[0].text')

# Skopiowanie gotowego tłumaczenia od razu do schowka (Ctrl+V)
echo -n "$TRANSLATED" | xclip -selection clipboard

echo "$TRANSLATED" | zenity --text-info \
  --title="DeepL Translation" \
  --width=550 \
  --height=350 \
  --font="Sans 11"
