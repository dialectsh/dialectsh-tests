# dialectsh tests

Compatibility tests for [dialectsh](https://github.com/dialectsh/dialectsh): test suites borrowed from other
projects, dialectsh's own differential fixtures, the harness that runs them against a dialectsh binary, and the
recorded reference observations ("goldens") the harness compares with.

This is a test-only repository. Nothing in it is linked into or shipped with dialectsh. Copyleft test material
(GNU bash, make and gawk tests, BusyBox, yash) lives here so that the dialectsh source tree has none. dialectsh's CI
checks this repository out at a pinned commit next to its own checkout; it is the only extra checkout CI makes.

The repository as a whole is not under one licence. Each imported folder keeps its upstream licence, named in its
`ORIGIN.toml` and listed in `LICENSES.md`. The top-level `LICENSE` (MIT) covers the harness, the tools, the
documentation and dialectsh's own fixtures under `harness/`.

## Layout

```text
<project>/ORIGIN.toml    upstream URL, ref, exact commit or hashed release archive, SPDX licence, file mappings, patches
<project>/MANIFEST.json  SHA256 and type of every imported file
<project>/patches/       local changes; imported files stay byte-identical to upstream
harness/                 the runner, its suite adapters, and dialectsh's own fixtures (harness/*/cases ...)
golden/<suite>/          recorded reference observations, with their own ORIGIN.toml
golden/BASELINE.json     known gaps: failures that do not fail CI (explained in KNOWN.md)
tools/                   import, update, verification, recording and self-tests
ci/                      the CI entry point, pinned reference releases, reference build notes
```

`ORIGINS.md` and `LICENSES.md` are generated from the `ORIGIN.toml` files
(`python3 -I tools/verify-origins.py --write-tables`).

## Running

Linux with Python 3.12+, bubblewrap (unprivileged user namespaces), GNU coreutils/timeout, Bash, Perl, patch, a
C compiler, CMake, bison, and the tools and locales the goldens were recorded with. On Debian or Ubuntu,
`ci/deps-debian.sh` installs all of them (CI runs it on ubuntu-24.04).

```sh
sudo sh ci/deps-debian.sh
# the CI job: verify origins, run every suite against the goldens (the build suites live against the pinned
# GNU make and ninja, fetched on first use), gate on golden/BASELINE.json
sh ci/compat.sh /path/to/dialectsh/proto/build

# the runner itself; --dsh takes the binary or the build directory that holds it
./run.sh --dsh /path/to/dialectsh/proto/build --list
./run.sh --dsh /path/to/dialectsh/proto/build --golden --suite bash-cases --suite zsh-cases
./run.sh --dsh /path/to/dialectsh/proto/build --live     # also runs the reference programs
```

`--golden` (the default) runs dialectsh and compares with the recorded observations; it needs no reference
program. `--live` runs both sides and refuses a reference whose version differs from the recording. References
are taken from PATH or from `BASH_REF`, `GNU_MAKE`, `JUST_REF`, `NU`, `JQ_REF`, `POSIX_REF`, `GAWK_REF`, `ZSH_REF`,
`NINJA_REF`, `TASK_REF` and `GNU_TAR`; `COMPAT_REFERENCE_PATH` sets the PATH inside the tests (default
`/usr/bin:/bin`).

Stdout gets one JSON line per suite and stderr a human summary; `--summary FILE` also writes per-suite
`*.details.jsonl` with every failing case. The raw exit status is nonzero whenever any case fails, known gaps
included; `tools/check-regressions.py --summary FILE` fails only on a new or changed failure, a changed case count,
a missing suite or a harness error.

Every command runs with `ulimit -v 4000000`, `ulimit -u 2000`, `nice -n 10` and `timeout 60`, in a bubblewrap
sandbox: read-only host filesystem, a private writable scratch directory under `.tmp/`, private PID, network and
UTS namespaces, the hostname `compat`, and synthetic passwd, group and hosts files. Test commands get an explicit
environment (`LC_ALL=C.UTF-8`, `TZ=UTC`, ...), not the caller's.

## Experimental Python suites

The [adapter for the experimental Python frontend](harness/python/README.md) runs selected CPython methods and intact
MicroPython scripts against a dialectsh development build of the private source tree (`--dialect python`; release
builds and the public export have no Python frontend). These suites are opt-in: `run.sh --list`, `ci/compat.sh` and
`golden/BASELINE.json` leave them out. Use `sh ci/python.sh /path/to/dialectsh/proto/build` for the two zero-failure
suites; add `--extended` before the build path to also check 331 more CPython methods against their own baseline.

## CPython Lib/test measurement

`cpython-libtest/` holds 57 CPython 3.13.18 `Lib/test` modules (with the helper modules and data files they load,
byte-identical, from the same release archive as `cpython-language/`) for standard-library modules the Python
frontend reimplements. They run unmodified against our own MIT `test.support` shim in `tools/libtest/support`, which
skips CPython-internal facilities (`cpython_only`, reference counts, object sizes, `_testcapi`, sub-interpreters,
child interpreters, big-memory tests) on every interpreter and enables no test resources. This is a measurement,
not a gate:

```sh
CPYTHON_REF=/path/to/python3.13 sh ci/python-libtest.sh /path/to/dialectsh/proto/build
```

Each module of `tools/libtest/MODULES.txt` runs as `-m unittest test.test_x` on `dsh --dialect python` and on CPython
(a check that the shim works), in its own working and temporary directory under `.tmp/`, with
`ulimit -v 4000000; ulimit -u 9000` and a 300 s timeout. The run writes `results.json`, `results.md` and per-module
logs; the recorded baseline is `golden/PYTHON-LIBTEST.md` (and `.json`). Modules that must not run are listed with
reasons in `tools/libtest/EXCLUDED.toml`, never patched. `tools/libtest/import-libtest.py ARCHIVE` re-creates the
import from `tools/libtest/SELECTION.txt`.

## Suites

`harness/SUITES.toml` lists every suite, its unit (case, upstream driver file, archive), case count and reference.
In short:

- dialectsh's own differential fixtures, copied from the dialectsh source tree's `proto/t` by
  `tools/sync-own-cases.py`: bash-cases, zsh-cases, make-cases, ninja-cases, task-cases, just-features, nu-cases,
  nu-diff, nu-table;
- upstream suites with their own expectations: posix (FreeBSD sh, Oils spec, mksh), zsh-ztst, nu-conformance, jq,
  onetrue-awk-bugs-fixed, hush-ported;
- upstream drivers compared with a reference: bash-upstream, make-upstream, busybox-ash, gawk-programs, toybox,
  toybox-0.8.15, bats-core, busybox-fixes, busybox-awk-ported, busybox-tar;
- archives compared with GNU tar: tar-go, tar-cpython, tar-libarchive, tar-busybox;
- real builds: make-real (Lua, LPeg, zlib, zstd, onetrue-awk), ninja-real (zlib, zstd, PCRE2 via CMake).

brush, just-bash, modernish, mvdan-sh, netbsd-sh, yash, zlib and zstd are kept with their origins for reference
and are not executed. Toybox `pkill.test` and `killall.test` are kept but never run: they kill processes by name.

## Own fixtures

The dialectsh source tree holds the authoritative copies of the own fixtures. After they change there:

```sh
python3 -I tools/sync-own-cases.py --from /path/to/dialectsh-checkout
./run.sh --record --suite bash-cases ...     # re-record the suites whose fixtures changed
python3 -I tools/write-golden-origins.py
```

The copies are byte-identical except that a case whose file name carries a development label is renamed, and a
comment line that cites a development note, tool or date is reworded; `--check` lists both. Line numbers and
behaviour are unchanged.

## Recording goldens

```sh
python3 -I tools/install-references.py --prefix "$PWD/.tmp/references"   # pinned releases, ci/reference-sources.toml
export PATH="$PWD/.tmp/references/bin:$PATH" COMPAT_REFERENCE_PATH="$PWD/.tmp/references/bin:/usr/bin:/bin"
python3 -I tools/record-dependencies.py
./run.sh --record --summary results/record/summary.jsonl
python3 -I tools/write-golden-origins.py
```

Recording runs only the references. A golden's header binds it to the cases, input files, manifests, patches and
adapters it was made from, and the runner refuses a stale one. Re-record instead of editing observations.
`golden/REFERENCE-VERSIONS.toml` and `golden/DEPENDENCIES.toml` name the reference builds and host tools of the
recording; the bash fixtures need findutils 4.11, coreutils 9.12 and a multibyte-aware `sort` on the recording
host (older tools change the reference's messages). After a reviewed change in the known gaps:

```sh
./run.sh --dsh BUILD --golden --summary results/golden/summary.jsonl
python3 -I tools/capture-baseline.py --summary results/golden/summary.jsonl --binary BUILD/dialectsh
```

## Publishing

Commit messages credit people only. Before a push, check the commits it would publish:

```sh
python3 -I tools/check-commits.py            # origin/main..HEAD; --all for the whole history
```

It fails on a Co-Authored-By trailer naming an AI coding assistant (Claude, Copilot, Codex, ChatGPT, OpenAI,
Gemini, Cursor, Aider), on a Claude-Session trailer, and on an assistant session link or "Generated with" line
anywhere in a message. It needs only this repository. `git config core.hooksPath tools/hooks` runs it on every
push (`tools/hooks/pre-push`).

## Adding or updating an upstream suite

```sh
python3 -I tools/import-project.py NAME https://github.com/ORG/PROJECT v1.2.3 \
  --path tests --license MIT --license-path LICENSE --harness harness/adapters.py
python3 -I tools/update.py NAME v1.2.4
python3 -I tools/verify-origins.py --write-tables
python3 -I tools/verify-origins.py            # offline: metadata, licences, every hash, uncovered files
python3 -I tools/verify-origins.py --network  # fetch each pinned upstream and compare every byte
python3 -I tools/selftest.py && python3 -I tools/selftest-more.py
```

`--path upstream:local` relocates; a release archive takes `--tarball URL --sha256 HASH`. File-level mappings
admit no unreviewed upstream additions. A suite is kept only when its `ORIGIN.toml` is complete and its licence is
clear: material with unresolved nested licensing, or cases labelled as taken from elsewhere without a source, is
left out rather than kept with a caveat.
