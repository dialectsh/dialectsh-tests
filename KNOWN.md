# Known gaps

`golden/BASELINE.json` lists every case that fails today, by suite. CI (`ci/compat.sh`) fails only when a case
outside that list fails, a listed case fails differently, a case count changes, a suite is missing or the harness
errs. This file explains the parts of that list that are not plain dialectsh gaps.

## Against dialectsh's own harness

dialectsh's source tree runs the same own fixtures with its own drivers (`proto/t/bash/run.sh`,
`proto/t/zsh/diff.sh`, `proto/t/make/diff.sh`, ...) against live reference programs on the developer's machine.
Here they run in golden mode inside the sandbox described in README.md. For the 0.1 release binary the two agree
except for the cases below. The rows marked * were last compared with the dialectsh harness before the fixtures
were synced from the 0.1.0 source tree; their counts here are for the release binary on the GitHub runner.

| Suite | dialectsh harness | here | Difference |
|---|---:|---:|---|
| bash-cases* | 255/255 | 273/281 | the 8 cases below |
| zsh-cases | 89/93 | 89/93 | none (same four cases fail in both; dialectsh 0.1.2) |
| make-cases* | 94/94 | 108/108 | none |
| ninja-cases* | 70/70 | 76/77 | `cross_tool_log` (see below) |
| task-cases* | 129/129 | 193/193 | none |
| just-features* | 876/880 | 883/883 | none |
| nu-cases | 1061/1061 | 1046/1046 | the dialectsh harness also runs 15 dialectsh-only expectations, which have no reference |
| nu-diff | 1885/1898 | 1885/1898 | none |
| nu-conformance | 1441/1441 | 1441/1441 | none |
| jq | 629/629 | 629/629 | none (dialectsh 0.1.2) |

bash-cases, seen only in the sandbox:

- `sig-report`, `sigreport-line`, `sigreport-more`, `wait-report`, `monitor-stop`, `ulimit`: both shells print a
  job's process id right-aligned in a five-column field (`    8 Quit`, `[1]+     2 Running` from `jobs -l`), but the
  ids themselves differ. In this sandbox's private PID namespace they are small and depend on how many processes
  each shell has started before: bash forks for every subshell and pipeline stage, dialectsh runs those as threads
  and forks only for external programs and `&` jobs. Where a case prints the id it differs outright; where it
  replaces the digits with `PID` or `N`, an id with one digit more or less shifts the column. On a host, where
  both shells see ids of the same width, the cases pass. A sandbox artefact, not a dialectsh gap.
- `exec-limit-trap-wait`: the case raises `ulimit -u 9000` before `exec timeout ...`. The sandbox caps processes at
  2000 (`ulimit -u 2000`, a hard limit), so the raise fails in both shells; bash still replaces itself with
  `timeout`, while dialectsh, with no limit set, runs its `timeout` applet in its own process (`ps` shows `bash`).
- `utils-locale-1211`: sort -f/-d/-i and key positions, uniq -w/-s and cut -c count characters in a UTF-8 locale
  in dialectsh, as with the multibyte patch Fedora and openSUSE carry. The reference is the pinned upstream
  coreutils 9.12, which has no such patch and counts bytes, so those lines differ. Not a dialectsh gap.

## Other notes

- `zsh-ztst/V03mathfunc.ztst/8` fails as a difference, or times out on a loaded machine; its baseline entry is a
  list of both kinds, which `tools/check-regressions.py` accepts. `tools/capture-baseline.py` writes one kind, so
  restore the list after a re-capture.

- `posix/oils/sh-options/0024` (listed, passes most runs): `echo baz &>> f` is `echo baz &` then `>> f` in sh, so
  the case prints the output of two background jobs started a few commands apart, and expects the first one first.
  bash forks each job and the first nearly always wins; dialectsh starts each `&` job as a new process of its own
  binary, which takes longer than those few commands, so about one run in five prints them in the other order.
  The upstream case is already marked flaky for dash.
- `make-cases/depfiles` (passes, not in the baseline): one step runs `make -j4`, and under heavy load the order of
  the two compile lines can differ from the recording. A failure there on a loaded runner is noise.
- The goldens were recorded with the tools and locales `ci/deps-debian.sh` installs; run that script on a Debian
  or Ubuntu host first, or a missing locale, `hexdump`, `xxd`, `ninja`, GNU parallel, BusyBox or the legacy zone
  names (`tzdata-legacy`: with `TZ=` glibc and dialectsh read the zone file `Universal`) show up as differences.
- bash-cases, toybox, make-cases, ninja-cases, task-cases and just-features (`recorded = "2026-12-15"` in
  `golden/REFERENCE-VERSIONS.toml`) were recorded on a host like the GitHub runner: Ubuntu 24.04, ext4, no
  SELinux, 4 CPUs, a user in a second group. The pinned reference builds of coreutils, findutils, sed, tar, gzip,
  gawk and bash were bound over their `/usr/bin` names (`bwrap --dev-bind / / --ro-bind REF /usr/bin/NAME ...`,
  references from `tools/install-references.py`), the reference make, just, ninja, task and bash were first on PATH,
  and `COMPAT_REFERENCE_PATH` was left at its default `/usr/bin:/bin`: a reference directory there shows up in
  the recorded output (`hash -t`, `type`, `_=`). grep stayed Ubuntu's (the pinned build has no PCRE, which
  `grep -P` needs), as did xxd and `uuencode`/`uudecode` (sharutils, which the toybox recording needs). The other
  suites keep their 2026-12-11/12 recording on the openSUSE development host that `golden/DEPENDENCIES.toml`
  describes; they replay the same on the runner. The reference bash rarely prints `wait_for: No record of
  process` in `bash-cases/chld-locale-jobs` (a race in bash); check a new recording for it.
- `toybox/ls.test` (listed): the pinned coreutils 9.12 `ls` no longer counts the newline in `-w`, so the
  reference fails toybox's `ls -w test 2` and the test stops there; dialectsh passes it and the rest of the file.
- `toybox-0.8.15/mv.test` and `split.test` (listed): `mv -i` answered no exits 1, as GNU mv 9.2 and later do, and
  `split -n` sizes its chunks as GNU split does; both differ from what toybox 0.8.15 expects.
- `posix/freebsd/builtins/read12.0` (listed, passes most runs): `read -t 3` must return within a quarter of a second of its
  limit, which a busy runner misses.
- `posix/freebsd/execution/bg11.0` and `bg13.0` (listed, pass most runs): the case signals a background job right
  after starting it and expects the job's TERM trap to run. dialectsh starts each `&` job as a new process of
  its own binary, so on a loaded machine the signal can arrive before the job has set its trap.
- bats-core runs on its own after the other golden suites, one driver file at a time (`ci/compat.sh`).
  `bats_pipe.bats` and `parallel.bats` (listed as timeouts) start many processes; every assertion passes, but
  on the GitHub runner they still take longer than the harness's fixed 60 s, while a 4-CPU VM finishes them in
  17 s and 41 s. `timeout.bats` (listed) checks that `run` reports `# timeout after 1s` for a 10 s sleep; on
  a loaded machine bats' kill of the timed-out test can find the process gone (`kill: No such process`), and
  the expected line is missing (seen on the runner and once in the VM). All three are
  timing on a slow shared runner, not dialectsh gaps; a raised limit would change `harness/common.py`, which
  every golden fingerprint binds.
- `toybox-0.8.15/tar.test` (`tar -P`, `tar without -P`) archives `/` and checks a checksum that includes its
  mode: 755 on a GitHub runner and on most hosts, 555 in a podman container started from the `ubuntu` image,
  where dialectsh fails those two upstream assertions.
- `bash-cases/audit-b54` (passes, not listed): a 65535-byte here-string must be a pipe. When the user's pipe
  buffers run short (`/proc/sys/fs/pipe-user-pages-soft`, many concurrent sandboxes on one account) new pipes get
  a single page, and dialectsh, which sizes the pipe it gets, uses a file instead; seen once in a loaded container.
- `ninja-cases/cross_tool_log` (listed): the case lets the host's `/usr/bin/ninja` write `.ninja_log` and then
  runs the ninja under test. Where the host ninja is older than 1.13 (Ubuntu 24.04 has 1.11), ninja 1.13 warns
  `build log version is too old; starting over` and rebuilds; dialectsh-ninja rebuilds the same way without the
  warning. A real, cosmetic dialectsh gap that shows only with an older host ninja; it passes where the host
  ninja is 1.13.
- make-real, ninja-real and ninja-cases run live (`ci/compat.sh`): they build with the host's compiler, CMake and
  binutils, whose output and object files differ between distributions, so dialectsh is compared with the pinned
  GNU make and ninja releases on the same host rather than with a recording.
- Upstream suites (posix, zsh-ztst, bash-upstream, make-upstream, busybox-ash, gawk-programs, toybox, tar-*) count
  each upstream case or driver file; many of their failures are features dialectsh does not implement, or
  reference failures shared by both sides (an upstream expectation that also fails for the reference counts as a
  failure).

## Intended differences in operand validation

- `toybox-0.8.15/tr.test`: the upstream "-t one arg" assertion expects
  `tr -t 1234` to copy `1234` and succeed. The bundled tr deliberately follows
  GNU operand validation: translation without `-d` or `-s` requires two strings,
  including with `-t`. It emits no stdout and exits 1 with a missing-operand
  diagnostic. Keep the upstream golden unchanged and record this intentional
  difference in the baseline. This also reproduces with DSH_NOFALLBACK=1.

## Changes with dialectsh 0.1.4

- `toybox-0.8.15/patch.test` (new in the baseline): for a header with an open quote and nothing else, `patch` says that
  only garbage was found in the input, in GNU patch's words, and exits 2, as the reference does. The upstream assertion
  wants toybox's words (`bad "filename`). The other 12 assertions pass.

## Changes with dialectsh 0.1.2

New entries in the baseline, each a difference that is meant or an improvement:

- `toybox/paste.test`: dialectsh now passes all 9 assertions; the reference fails the one with combining characters
  after `-d` and stops there, so the two differ.
- `toybox/lsattr.test`: dialectsh's `lsattr` now works on the sandbox's files and passes 6 of 7 assertions; the
  reference fails the first one and stops.
- `toybox-0.8.15/tac.test`: `tac` names a missing file in GNU's words (`failed to open 'X' for reading: ...`), as the
  reference does. The upstream assertion wants toybox's words, and its failure output holds the time of the run, so
  the recording and a new run always differ.
- `posix/mksh/0618/xtrace-1`: the case writes `#!$__progname` with `print` and runs the file, named `bash`. The harness
  sets `__progname=bash`. dialectsh's sh has `print` now, so the file gets the line `#!bash`, names itself as its
  interpreter and cannot run (too many levels of symbolic links, as with bash). The recorded shell has no `print` and
  wrote no such line.
- `zsh-ztst/B12limit.ztst/0`: the file's preparation stops where `zmodload zsh/rlimits` fails, as it now does in
  dialectsh, whose script mode has no such module. The case passed before only because the preparation went on.
- `zsh-ztst/D06subscript.ztst/20`: needs an array that an earlier case declares; alone, `$empty[(i)]` of an unset name is
  empty, in the reference too.
- `zsh-ztst/V05styles.ztst/8`: expects a style that an earlier case sets; alone it fails in the reference too. It passed
  before because `zstyle` was refused with the status the case wants.

Entries removed because the cases pass now, in every run on two systems (Debian 13 with `ci/deps-debian.sh` and openSUSE
Tumbleweed, one run held to 2 CPUs):

- `jq` (all 34): module search and bindings, nesting limits, and messages for bad escapes, tokens and labels.
- `gawk-programs` (304): arrays of arrays, `|&`, indirect calls, `gensub`, sorting, `-o` and gawk's messages.
- `posix` (264): `set -A` arrays, `${v:o:l}`, `let`, `print`, `function`, `read` options and statuses in sh.
- `busybox-ash` (48): the same sh extensions, and `read`, `printf` and here-document details.
- `zsh-ztst` (553) and `zsh-cases` (2): parameter flags, patterns, `typeset`, `zstyle`, `zformat` and prompt escapes.
- `tar-go` (12), `tar-libarchive` (26), `tar-cpython` (2), `tar-busybox` (1): damaged and unusual headers, sparse and PAX
  members are read as GNU tar reads them.
- `onetrue-awk-bugs-fixed/system-status`: awk's `system()` reports a command killed by a signal as upstream does.

More cases pass in `bash-upstream`, `make-upstream`, `busybox-fixes`, `toybox` and `toybox-0.8.15`. Their entries stay until a
run on the CI runner shows that they pass there too: they depend on the machine or on time.
