#!/usr/bin/env bash
# Fedora/RHEL: installonly packages (kernels) other than the running one and the two newest.
WHAT='old kernel packages (dnf)'
RISK='none (running + 2 newest kept)'
# -C: cache only, never refreshes metadata (check stays offline and rootless).
# --latest-limit=-2: all but the 2 newest per package name; running kernel dropped by its NVRA.
pkgs()  { dnf -C -q repoquery --installed --installonly --latest-limit=-2 --qf '%{name}-%{version}-%{release}.%{arch}\n' 2>/dev/null | grep -vF -- "$(uname -r)"; }
size()  {
  need dnf rpm || return 3
  mapfile -t p < <(pkgs)
  ((${#p[@]})) || { echo 0; return; }   # rpm -q with no args errors
  rpm -q --qf '%{SIZE}\n' "${p[@]}" | awk '{s+=$1} END{print s+0}'
}
purge() { mapfile -t p < <(pkgs); as_root dnf remove -y "${p[@]}"; }
. "$(dirname "$0")/lib.sh"
