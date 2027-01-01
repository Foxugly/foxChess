#!/usr/bin/env bash
#
# foxChess — préparation de la machine, UNE fois, en root (relançable sans risque).
#
# L'application a son propre utilisateur Unix (OPERATIONS.md, backlog #19) :
#   /srv/foxchess/foxChess   code et venv, foxchess:foxchess 750 — illisible pour les autres sites
#   /srv/foxchess/static     fichiers statiques, groupe www-data : nginx ne lit que cela
# Aucun sudo. Ni base, ni Stockfish, ni unité ici (deploy/README.md, puis le déploiement).
set -euo pipefail
umask 027
REPO=https://github.com/Foxugly/foxChess.git
ROOT=/srv/foxchess
APP=$ROOT/foxChess

id foxchess >/dev/null 2>&1 || useradd --system --user-group --home-dir "$ROOT" --no-create-home --shell /usr/sbin/nologin foxchess
install -d -m 755 -o root -g root "$ROOT"
install -d -m 750 -o foxchess -g foxchess "$APP"
install -d -m 2750 -o foxchess -g www-data "$ROOT/static"

if [ ! -d "$APP/.git" ]; then
  sudo -u foxchess bash -c "umask 027; git clone --quiet $REPO $APP"
fi
if [ ! -x "$APP/.venv/bin/python" ]; then
  sudo -u foxchess bash -c "umask 027; cd $APP && /usr/bin/python3.14 -m venv .venv \
    && .venv/bin/pip install --quiet --no-cache-dir --require-hashes --no-deps -r requirements.txt && .venv/bin/pip check"
fi
echo "[box-setup] $(id foxchess) ; $APP prêt"
