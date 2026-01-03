#!/bin/sh
TOKEN="8545576902:AAFVxHlm3Fqd9b8WGriYUPHyAo_4hnA9ZUY"
CHAT_ID="2103388259"

send_message() {
  curl -s -X POST \
    "https://api.telegram.org/bot${TOKEN}/sendMessage" \
    -d "chat_id=${CHAT_ID}" \
    -d "text=$1" >/dev/null
}

while true; do
  # Читаем raw-запрос
  REQUEST=$(timeout 10 socat - TCP-LISTEN:8080,reuseaddr,fork 2>/dev/null)
  [ -z "$REQUEST" ] && continue

  # Извлекаем тело после заголовков (первый пустой \r\n)
  BODY=$(echo "$REQUEST" | sed -n '/^\r*$/,$p' | tail -n +2)

  # Парсим JSON
  ALERTNAME=$(echo "$BODY" | jq -r '.alerts[0].labels.alertname // empty' 2>/dev/null)
  STATUS=$(echo "$BODY" | jq -r '.alerts[0].status // empty' 2>/dev/null)

  if [ -n "$ALERTNAME" ] && [ -n "$STATUS" ]; then
    case "$STATUS" in
      firing)   MSG="🚨 FIRED: $ALERTNAME" ;;
      resolved) MSG="✅ RESOLVED: $ALERTNAME" ;;
      *)        MSG="⚠️ $STATUS: $ALERTNAME" ;;
    esac
    send_message "$MSG"
  fi
done
