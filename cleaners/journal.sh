#!/usr/bin/env bash
# systemd journal above 100M.
WHAT='systemd journal (down to 100M)'
RISK='older logs lost'
KEEP=$((100 << 20))
size()  { local u; u=$(du_bytes /var/log/journal); echo $(( u > KEEP ? u - KEEP : 0 )); }
purge() { as_root journalctl --vacuum-size=100M; }
. "$(dirname "$0")/lib.sh"
