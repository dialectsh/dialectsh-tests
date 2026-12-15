# SPDX-License-Identifier: MIT
# Environment adapter for GPL BusyBox-derived Bats translations, in disposable copies.
setup() {
  T=$BATS_TEST_TMPDIR
  mkdir -p "$T/bin" "$T/work"
  for app in "$COMPAT_LINKS"/*; do ln -s "$app" "$T/bin/${app##*/}"; done
  export LC_ALL=C TZ=UTC
  cd "$T/work"
}
teardown() { cd /; hash -r; }
