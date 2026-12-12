#!/usr/bin/env bash
backup() {
  [ -n "${GITHUB_TOKEN:-}" ] || return
  cd /tmp && rm -rf data-backup && mkdir -p data-backup/data
  cp -a /app/data/. data-backup/data/ 2>/dev/null
  rm -rf data-backup/data/venv data-backup/data/tools
  python3 - <<'PYEOF'
import sqlite3, glob
for db in glob.glob('/tmp/data-backup/data/**/*.db', recursive=True):
    try:
        src=sqlite3.connect(db); dst=sqlite3.connect(db+'.bak'); src.backup(dst); dst.close(); src.close()
        import os; os.replace(db+'.bak', db)
    except Exception: pass
PYEOF
  tar czf - -C /tmp/data-backup data 2>/dev/null | openssl enc -aes-256-cbc -salt -pbkdf2 -pass pass:"$PANEL_PASSWORD" -out /tmp/backup.enc 2>/dev/null || return
  rm -rf /tmp/data-push && git clone -q --depth 1 "https://x-access-token:${GITHUB_TOKEN}@github.com/sghchgfxvju/tg-persona-data.git" /tmp/data-push 2>/dev/null || mkdir -p /tmp/data-push
  cd /tmp/data-push && [ -f backup.enc ] && cp backup.enc backup.prev.enc; cp /tmp/backup.enc . && rm -rf .git && git init -q && git add backup.enc backup.prev.enc 2>/dev/null; git add backup.enc && git -c user.email=backup@local -c user.name=backup commit -qm backup && git push -qf "https://x-access-token:${GITHUB_TOKEN}@github.com/sghchgfxvju/tg-persona-data.git" HEAD:main 2>/dev/null
}
sleep 20; backup
while true; do sleep 120; backup; done
