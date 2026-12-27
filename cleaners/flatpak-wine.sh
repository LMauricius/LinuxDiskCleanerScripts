#!/usr/bin/env bash
# Flatpak Wine app, its org.winehq.Wine.* extensions, and its runtime branch if no other app uses it.
WHAT='Flatpak Wine + its runtime stack'
RISK='lose flatpak Wine (native ~/.wine and ~/.var data kept)'
APP=org.winehq.Wine
refs() {
  flatpak info --system "$APP" &>/dev/null || return 0
  local br a used=
  br=$(flatpak info --system -m "$APP" | sed -n 's/^runtime=.*\///p')
  # Keep the runtime branch if any other app runs on it.
  for a in $(flatpak list --system --app --columns=application); do
    [[ $a != "$APP" ]] && flatpak info --system -m "$a" | grep -q "^runtime=.*/$br\$" && used=1
  done
  # App + its org.winehq.Wine.* extensions, plus the runtime branch when unshared.
  { flatpak list --system --columns=ref | grep -E "^${APP//./\\.}[/.]"
    [[ $used ]] || flatpak list --system --runtime --columns=ref | grep -E "/$br\$"; } | sort -u
}
size()  { need flatpak || return 3; mapfile -t r < <(refs); du_bytes $(for x in "${r[@]}"; do flatpak info --system --show-location "$x"; done); }
purge() {
  mapfile -t r < <(refs)
  # Pinned Wine runtimes (e.g. dxvk) refuse removal until unpinned.
  flatpak pin --system 2>/dev/null | grep -i winehq | while read -r p; do as_root flatpak pin --system --remove "$p"; done
  as_root flatpak uninstall --system -y --noninteractive "${r[@]}"
}
. "$(dirname "$0")/lib.sh"
