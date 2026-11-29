#!/bin/sh
# Автонастройка n8n: выполняется контейнером n8n-init при каждом `docker compose up`.
set -e

echo "[init] 1/2 Credentials из .env"
node /bootstrap/make-credentials.js > /tmp/credentials.json
n8n import:credentials --input=/tmp/credentials.json
rm -f /tmp/credentials.json

WF_FILE=/bootstrap/workflows/sync.json
MARKER=/home/node/.n8n/.workflow-imported

echo "[init] 2/2 Схема"
if [ ! -f "$WF_FILE" ]; then
  echo "[init] $WF_FILE ещё нет — пропускаю (соберите схему в UI и экспортируйте сюда)"
elif [ -f "$MARKER" ]; then
  echo "[init] Схема уже импортирована ранее — не перезаписываю изменения из UI"
else
  WF_ID=$(node -e "console.log(require('$WF_FILE').id || '')")
  if [ -z "$WF_ID" ]; then
    echo "[init] В $WF_FILE нет поля id"; exit 1
  fi
  n8n import:workflow --input="$WF_FILE"
  n8n publish:workflow --id="$WF_ID"      # включаем расписание
  touch "$MARKER"
  echo "[init] Схема $WF_ID импортирована и опубликована"
fi
echo "[init] Готово"