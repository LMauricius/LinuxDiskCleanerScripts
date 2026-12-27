#!/usr/bin/env bash
# Fedora/RHEL: dnf package and metadata cache (dnf5 uses libdnf5/, dnf4 uses dnf/).
WHAT='dnf package cache'
RISK='none (metadata and packages re-download)'
size()  { need dnf || return 3; du_bytes /var/cache/libdnf5 /var/cache/dnf; }
purge() { as_root dnf clean all; }
. "$(dirname "$0")/lib.sh"
