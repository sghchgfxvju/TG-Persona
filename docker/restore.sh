#!/usr/bin/env bash
[ -n "${GITHUB_TOKEN:-}" ] || exit 0
cd /tmp && rm -rf data-restore
git clone -q --depth 1 "https://x-access-token:${GITHUB_TOKEN}@github.com/sghchgfxvju/tg-persona-data.git" data-restore 2>/dev/null || exit 0
[ -f data-restore/backup.enc ] || exit 0
openssl enc -d -aes-256-cbc -pbkdf2 -pass pass:"$PANEL_PASSWORD" -in data-restore/backup.enc 2>/dev/null | tar xzf - -C /app 2>/dev/null && echo restored || echo restore-failed
