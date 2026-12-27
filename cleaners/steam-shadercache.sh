#!/usr/bin/env bash
# Steam per-game compiled shaders; rebuilt on demand.
D=$HOME/.local/share/Steam/steamapps/shadercache
WHAT='Steam shader cache'
RISK='stutter while shaders rebuild'
size()  { du_in "$D"; }
purge() { pgrep -x steam >/dev/null && { echo 'close Steam first' >&2; return 1; }; find "$D" -mindepth 1 -delete; }
. "$(dirname "$0")/lib.sh"
