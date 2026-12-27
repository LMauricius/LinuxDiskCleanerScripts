#!/usr/bin/env bash
# Interrupted Steam downloads.
D=$HOME/.local/share/Steam/steamapps/downloading
WHAT='Steam unfinished downloads'
RISK='queued updates re-download'
size()  { du_in "$D"; }
purge() { pgrep -x steam >/dev/null && { echo 'close Steam first' >&2; return 1; }; find "$D" -mindepth 1 -delete; }
. "$(dirname "$0")/lib.sh"
