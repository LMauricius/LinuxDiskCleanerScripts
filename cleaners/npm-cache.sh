#!/usr/bin/env bash
# npm content-addressable cache.
WHAT='npm cache'
RISK='packages re-download on next install'
size()  { need npm || return 3; du_bytes "$(npm config get cache)/_cacache"; }
purge() { npm cache clean --force; }
. "$(dirname "$0")/lib.sh"
