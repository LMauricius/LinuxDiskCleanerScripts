#!/usr/bin/env bash
# Go module download cache.
WHAT='Go module cache'
RISK='modules re-download on next build'
size()  { need go || return 3; du_bytes "$(go env GOMODCACHE)"; }
purge() { go clean -modcache; }
. "$(dirname "$0")/lib.sh"
