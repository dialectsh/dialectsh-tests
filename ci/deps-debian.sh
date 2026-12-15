#!/bin/sh
# SPDX-License-Identifier: MIT
# Everything the suites need on a Debian or Ubuntu host (CI: ubuntu-24.04; rehearsed on Debian 13 too), as root:
#   sudo sh ci/deps-debian.sh
# The goldens were recorded with these tools and locales present; a host without one sees differences that are
# not dialectsh's (a missing locale, hexdump, xxd, GNU time, ninja, GNU parallel, BusyBox or the legacy zone names).
set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  bash binutils bison bsdextrautils bubblewrap busybox bzip2 ca-certificates cmake coreutils file findutils g++ gcc \
  git grep locales make ninja-build parallel patch perl procps psmisc python3 sed time tzdata tzdata-legacy xxd xz-utils
# the locales the cases name (glibc's normalized names, such as ja_JP.eucjp, come with them)
while read -r name input charset; do
  # localedef exits nonzero on warnings (SHIFT_JIS is not ASCII-compatible); check the result instead
  localedef -i "$input" -f "$charset" "$name" 2>/dev/null || :
  [ "$(LC_ALL=$name locale charmap 2>/dev/null)" = "$charset" ] || echo "deps: locale $name not generated" >&2
done <<'EOF'
en_US.UTF-8 en_US UTF-8
en_US en_US ISO-8859-1
en_US.ISO-8859-1 en_US ISO-8859-1
en_AU.UTF-8 en_AU UTF-8
de_DE.UTF-8 de_DE UTF-8
de_DE de_DE ISO-8859-1
fr_FR fr_FR ISO-8859-1
fr_FR.ISO-8859-1 fr_FR ISO-8859-1
tr_TR.UTF-8 tr_TR UTF-8
ru_RU.KOI8-R ru_RU KOI8-R
ja_JP.UTF-8 ja_JP UTF-8
ja_JP.EUC-JP ja_JP EUC-JP
ja_JP.SJIS ja_JP SHIFT_JIS
zh_TW zh_TW BIG5
zh_TW.BIG5 zh_TW BIG5
zh_TW.UTF-8 zh_TW UTF-8
zh_HK.BIG5-HKSCS zh_HK BIG5-HKSCS
EOF
# the suites run in bubblewrap sandboxes, which need unprivileged user namespaces; Ubuntu 24.04's AppArmor policy
# restricts them by default (no such setting, or a read-only /proc/sys in a container: nothing to do)
if [ -e /proc/sys/kernel/apparmor_restrict_unprivileged_userns ]; then
  sysctl -w kernel.apparmor_restrict_unprivileged_userns=0 || :
fi
