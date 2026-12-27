#!/usr/bin/env bash
# snapd download cache; only files not hardlinked into /var/lib/snapd/snaps free space.
D=/var/lib/snapd/cache
WHAT='snapd download cache'
RISK='none'
size()  { need snap || return 3; need_root || return 2; as_root find "$D" -type f -links 1 -printf '%s\n' 2>/dev/null | awk '{s+=$1} END{print s+0}'; }
purge() { as_root find "$D" -type f -delete; }
. "$(dirname "$0")/lib.sh"
