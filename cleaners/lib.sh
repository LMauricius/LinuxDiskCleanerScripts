# cleaners/lib.sh: shared dispatcher, sourced LAST by every cleaner.
#
# A cleaner defines:
#   WHAT, RISK  one-line table cells
#   size()      echo reclaimable bytes (0 = nothing); return 2 = needs root;
#               return 3 = n/a on this system (echo the reason instead of bytes)
#   purge()     do the cleanup (its stdout is sent to stderr)
# Every cleaner: <name>.sh check|purge -> markdown table (header + one row) on stdout.

set -uo pipefail   # no -e: probes inside size() may fail by design
export LC_ALL=C    # stable tool output to parse; '.' decimals in numfmt

NAME=$(basename "$0" .sh)
MODE=${1:-}
case $MODE in check|purge) ;; *) echo "usage: $NAME.sh check|purge" >&2; exit 64 ;; esac

# --- Utilities ---

# Root prefix: check must never prompt (sudo -n), purge may.
SUDO=()
if ((EUID)); then [[ $MODE == check ]] && SUDO=(sudo -n) || SUDO=(sudo); fi

# as_root CMD...: run CMD as root (prefix chosen above).
as_root() { "${SUDO[@]}" "$@"; }

# need_root: true if as_root will work; size() does `need_root || return 2`.
need_root() { ((EUID == 0)) || "${SUDO[@]}" true 2>/dev/null; }

# need CMD...: true if every CMD exists, else echo 'no CMD'; size() does `need X || return 3`.
# Needed so cleaners built for other setups (apt vs dnf, snap, docker...) skip instead of failing.
need() { local c; for c; do command -v "$c" >/dev/null || { echo "no $c"; return 3; }; done; }

# du_bytes PATH...: disk usage of paths, missing ones count 0.
# Needed because du with no args measures "." and errors on missing paths.
du_bytes() { (($#)) || { echo 0; return; }; { du -sB1 -- "$@" 2>/dev/null || :; } | awk '{s+=$1} END{print s+0}'; }

# du_in DIR: disk usage of DIR's contents (incl. dotfiles), without the dir inode.
# Needed for "empty this dir" cleaners, whose after-size must reach 0.
du_in() { { find "$1" -mindepth 1 -maxdepth 1 -exec du -sB1 {} + 2>/dev/null || :; } | awk '{s+=$1} END{print s+0}'; }

row() { printf '| %s | %s | %s | %s |\n' "$NAME" "$WHAT" "$1" "$2"; }
fmt() { numfmt --to=iec --round=nearest "$1"; }

# --- Dispatch ---

printf '| Cleaner | What | %s | Risk |\n|---|---|---|---|\n' "$([[ $MODE == check ]] && echo Size || echo Freed)"

before=$(size); rc=$?
((rc == 3)) && { row - "n/a ($before)"; exit 0; }   # skipped in both modes: purge never runs
if ((rc)); then row '?' "$( ((rc == 2)) && echo 'needs sudo; ')$RISK"; exit "$rc"; fi
[[ $MODE == check ]] && { row "$(fmt "$before")" "$RISK"; exit 0; }

((before)) || { row 0 'nothing to purge'; exit 0; }
purge >&2 || { row '?' "purge failed; $RISK"; exit 1; }
after=$(size) || after=$before
freed=$((before - after)); ((freed < 0)) && freed=0
row "$(fmt "$freed")" "$RISK"
