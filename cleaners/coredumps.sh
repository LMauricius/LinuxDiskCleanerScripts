#!/usr/bin/env bash
# systemd-coredump crash dumps (dir is world-readable, so size needs no root).
D=/var/lib/systemd/coredump
WHAT='systemd coredumps'
RISK='none (lose crash dumps for debugging)'
size()  { du_in "$D"; }
purge() { as_root find "$D" -mindepth 1 -delete; }
. "$(dirname "$0")/lib.sh"
