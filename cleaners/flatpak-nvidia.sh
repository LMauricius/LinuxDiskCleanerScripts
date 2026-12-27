#!/usr/bin/env bash
# Flatpak NVIDIA GL/VAAPI extensions; useless when no NVIDIA driver is loaded.
WHAT='Flatpak NVIDIA extensions (no NVIDIA driver loaded)'
RISK='re-pulled if you boot with NVIDIA driver'
refs() { [[ -e /proc/driver/nvidia ]] || flatpak list --system --runtime --columns=ref 2>/dev/null | grep -E '\.nvidia[-/]'; }
# One du call over all deploy dirs: refs share hardlinked ostree objects, counted once.
size()  { need flatpak || return 3; mapfile -t r < <(refs); du_bytes $(for x in "${r[@]}"; do flatpak info --system --show-location "$x"; done); }
purge() { mapfile -t r < <(refs); as_root flatpak uninstall --system -y --noninteractive "${r[@]}"; }
. "$(dirname "$0")/lib.sh"
