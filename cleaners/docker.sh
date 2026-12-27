#!/usr/bin/env bash
# Unused Docker images, stopped containers, networks, build cache (volumes kept).
WHAT='Docker unused data (volumes kept)'
RISK='images re-pull; stopped containers deleted'
dk() { if docker info &>/dev/null; then docker "$@"; else as_root docker "$@"; fi; }
size() {
  need docker || return 3
  docker info &>/dev/null || need_root || return 2
  # Reclaimable is SI text like "1.2GB (50%)"; keep number+prefix for numfmt.
  dk system df --format '{{.Type}}\t{{.Reclaimable}}' | grep -v '^Local Volumes' | cut -f2 | sed 's/ .*//; s/B$//' | tr k K | numfmt --from=si | awk '{s+=$1} END{print s+0}'
}
purge() { dk system prune -af; }
. "$(dirname "$0")/lib.sh"
