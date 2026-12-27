#!/usr/bin/env bash
# KDE Baloo file-search index (its extractor crash-loops into coredumps).
WHAT='Baloo file index (disables indexing)'
RISK='no KDE file content search'
B=$(command -v balooctl6 || command -v balooctl)
size()  { [[ $B ]] || { echo 'no balooctl'; return 3; }; du_bytes "$HOME/.local/share/baloo"; }
purge() { "$B" disable && "$B" purge; }
. "$(dirname "$0")/lib.sh"
