#!/usr/bin/env bash
# Stale copy of an old ~/.cache; nothing reads it.
WHAT='~/.cache-bk: stale copy of old cache'
RISK='huggingface models inside are lost (re-download)'
size()  { du_bytes "$HOME/.cache-bk"; }
purge() { rm -rf -- "$HOME/.cache-bk"; }
. "$(dirname "$0")/lib.sh"
