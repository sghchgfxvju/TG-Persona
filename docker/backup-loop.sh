#!/usr/bin/env bash
while true; do
  sleep 300
  [ -n "${GITHUB_TOKEN:-}" ] || continue
  cd /tmp && rm -rf data-backup && mkdir data-backup
  tar czf - -C /app data --exclude=data/venv --exclude=data/tools 2>/dev/null | openssl enc -aes-256-cbc -salt -pbkdf2 -pass pass:"$PANEL_PASSWORD" -out data-backup/backup.enc 2>/dev/null || continue
  cd data-backup && git init -q && git add backup.enc && git -c user.email=backup@local -c user.name=backup commit -qm backup && git push -qf "https://x-access-token:${GITHUB_TOKEN}@github.com/sghchgfxvju/tg-persona-data.git" HEAD:main 2>/dev/null
done
