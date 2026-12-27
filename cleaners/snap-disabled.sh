#!/usr/bin/env bash
# Snap revisions kept after refresh; purge also caps future ones (refresh.retain=2).
WHAT='disabled snap revisions'
RISK='none (no rollback to old revisions)'
revs() { snap list --all 2>/dev/null | awk '$NF ~ /disabled/ {print $1, $3}'; }
size()  { need snap || return 3; revs | while read -r n r; do stat -c %s "/var/lib/snapd/snaps/${n}_$r.snap"; done | awk '{s+=$1} END{print s+0}'; }
purge() { revs | while read -r n r; do as_root snap remove "$n" --revision="$r" </dev/null || return 1; done && as_root snap set system refresh.retain=2; }
. "$(dirname "$0")/lib.sh"
