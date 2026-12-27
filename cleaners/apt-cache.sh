#!/usr/bin/env bash
# Downloaded .deb archives and package lists cache.
WHAT='apt package cache'
RISK='none (packages re-download if reinstalled)'
size()  { need apt-get || return 3; du_bytes /var/cache/apt/archives/*.deb /var/cache/apt/*.bin; }
purge() { as_root apt-get clean; }
. "$(dirname "$0")/lib.sh"
