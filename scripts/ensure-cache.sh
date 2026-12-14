#!/bin/sh
# Prints a cached data file, (re)downloading it first when needed.
#
#   ensure-cache.sh tree       -> .cache/tree.json      (scripts/fetch-tree.py)
#   ensure-cache.sh leveling   -> .cache/leveling.json  (scripts/fetch-leveling.py)
#
# The QML used to download these only when the file was missing, so a
# cache made in one season (e.g. the 0.5 tree) was kept forever. Now the
# file is refreshed when:
#   - it is missing,
#   - it was fetched for another season (bump SEASON on each new league),
#   - it is older than MAX_AGE_DAYS (upstream guides get fixed mid-league).
# If the refresh fails (offline, GitHub down) the old file is still served.

SEASON="1.0"
# Bump when fetch-*.py changes the shape of what it writes (r2: tree nodes
# carry hideConnection).
DATA_REV="r2"
MAX_AGE_DAYS=7

BASE="$HOME/.config/quickshell/poe2"
CACHE="$BASE/.cache"

case "$1" in
    tree)     FILE="$CACHE/tree.json";     FETCH="$BASE/scripts/fetch-tree.py" ;;
    leveling) FILE="$CACHE/leveling.json"; FETCH="$BASE/scripts/fetch-leveling.py" ;;
    *) echo "usage: $0 tree|leveling" >&2; exit 2 ;;
esac
STAMP="$CACHE/$1.season"

# ActTracker and RewardChecklist ask for "leveling" at the same moment on
# startup: serialise so only one downloads and nobody reads a half-written file.
mkdir -p "$CACHE"
exec 9>"$CACHE/.$1.lock"
command -v flock >/dev/null 2>&1 && flock 9

need=0
if [ ! -s "$FILE" ]; then
    need=1
elif [ "$(cat "$STAMP" 2>/dev/null)" != "$SEASON/$DATA_REV" ]; then
    need=1
elif [ -n "$(find "$FILE" -mtime +"$MAX_AGE_DAYS" 2>/dev/null)" ]; then
    need=1
fi

if [ "$need" = 1 ]; then
    if /usr/bin/python3 "$FETCH" >&2; then
        printf '%s' "$SEASON/$DATA_REV" > "$STAMP"
    else
        echo "ensure-cache: refresh of $1 failed, using the existing file" >&2
    fi
fi

[ -s "$FILE" ] || exit 1
cat "$FILE"
