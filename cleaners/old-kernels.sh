#!/usr/bin/env bash
# Debian/Ubuntu: kernel packages other than the running one and the two newest (Ubuntu's own keep policy).
WHAT='old kernel packages'
RISK='none (running + 2 newest kept)'
pkgs() {
  local all keep v abi
  all=$(dpkg-query -W -f='${db:Status-Status} ${Package}\n' 'linux-image-[0-9]*' 2>/dev/null | awk '$1=="installed"{sub("linux-image-","",$2); print $2}' | sort -V)
  keep=$(printf '%s\n' "$(uname -r)" "$(tail -n2 <<<"$all")")
  for v in $(grep -vxF "$keep" <<<"$all"); do
    abi=${v%-*}   # 6.8.0-149-generic -> 6.8.0-149: matches image/modules/headers/tools of that ABI
    dpkg-query -W -f='${db:Status-Status} ${Installed-Size} ${Package}\n' | awk '$1=="installed"{print $2, $3}' | grep -E -- "-${abi//./\\.}(-|\$)"
  done
}
size()  { need dpkg-query apt-get || return 3; pkgs | awk '{s+=$1*1024} END{print s+0}'; }
purge() { mapfile -t p < <(pkgs | cut -d' ' -f2); as_root apt-get purge -y "${p[@]}"; }
. "$(dirname "$0")/lib.sh"
