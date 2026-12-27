#!/usr/bin/env bash
# ext4 root-reserved blocks above 1% of the root filesystem.
WHAT='ext4 root reserve on / (down to 1%)'
RISK='less root-only emergency space'
size() {
  [[ $(findmnt -no FSTYPE /) == ext[234] ]] || { echo '/ is not ext2/3/4'; return 3; }
  local bs blocks free avail r
  read -r bs blocks free avail < <(stat -f -c '%S %b %f %a' /)
  r=$(( free - avail - blocks / 100 )); ((r > 0)) || r=0
  echo $(( r * bs ))
}
purge() { as_root tune2fs -m 1 "$(findmnt -no SOURCE /)"; }
. "$(dirname "$0")/lib.sh"
