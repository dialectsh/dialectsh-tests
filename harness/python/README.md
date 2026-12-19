<!-- SPDX-License-Identifier: MIT -->
# Experimental Python frontend compatibility suites

These opt-in suites exercise the experimental Python frontend (`--dialect python`) of a dialectsh development build of the private source tree. Release builds and the public export have no Python frontend, so these suites are not in the default suite list, `ci/compat.sh` or `golden/BASELINE.json`.

## Run offline

From the test repository root on Linux with bubblewrap, pass the development build directory (`proto/build`) or the binary in it. The script stages the Lua runtime from the sibling `proto/lib` (and `proto/lib/clitools`) that the Python frontend loads at run time. Use the first command for the original two suites and the second to include the extended CPython selection.

```sh
sh ci/python.sh ../dialectsh/proto/build
sh ci/python.sh --extended ../dialectsh/proto/build
```

The script verifies origins and creates a new results directory per run. It checks the original suites against the [zero-failure baseline](../../golden/PYTHON-BASELINE.json). With `--extended` it then checks `extended/summary.jsonl` against the [extended baseline](../../golden/PYTHON-EXTENDED-BASELINE.json). Each summary has adjacent per-suite details. New failures, changed failure classes, missing cases and harness errors fail the check. Improvements can pass before the baseline is tightened.

For raw results, select suites explicitly. The raw runner exits 1 if any case fails, even for known gaps. Check its summary and details before running the baseline check.

```sh
./run.sh --list --suite python-cpython --suite python-micropython --suite python-cpython-extended
LIB="--dsh-lib ../dialectsh/proto/lib --dsh-lua ../dialectsh/proto/lib/clitools"
./run.sh --dsh ../dialectsh/proto/build $LIB --golden \
  --suite python-cpython --suite python-micropython --summary results/python-raw/summary.jsonl
python3 -I tools/check-regressions.py --baseline golden/PYTHON-BASELINE.json \
  --summary results/python-raw/summary.jsonl

./run.sh --dsh ../dialectsh/proto/build $LIB --golden \
  --suite python-cpython-extended --summary results/python-extended/summary.jsonl
python3 -I tools/check-regressions.py --baseline golden/PYTHON-EXTENDED-BASELINE.json \
  --summary results/python-extended/summary.jsonl
```

## Run live

Use a CPython 3.13.18 executable outside `/tmp`. The sandbox hides installations under `/tmp`. A development build needs its Lua runtime staged with `--dsh-lib` and `--dsh-lua`, as below.

```sh
export CPYTHON_REF=/path/to/python3.13
./run.sh --dsh ../dialectsh/proto/build --dsh-lib ../dialectsh/proto/lib \
  --dsh-lua ../dialectsh/proto/lib/clitools --live \
  --suite python-cpython --suite python-micropython --suite python-cpython-extended \
  --summary results/python-live/summary.jsonl
```

The combined live summary is for inspection. To check a baseline directly, use the same suite groupings as in the two raw commands.

## What counts as a pass

| Suite | Unit | Compared result |
| --- | --- | --- |
| [python-cpython](cases.txt) | 223 methods from 23 unmodified files | Successful exit, empty stderr and matching completion marker with a positive check count |
| [python-cpython-extended](extended.txt) | 331 additional methods from 13 unmodified files | Same comparison as the first selection |
| [python-micropython](../../micropython-basics/ORIGIN.toml) | 67 complete scripts in tests/basics | Exit status and stdout bytes with empty stderr |

The [CPython files](../../cpython-language/ORIGIN.toml) are pinned to 3.13.18. Four files contribute different methods to both lists. The extended selection covers 240 structural pattern matching methods and 91 methods on dictionaries and views, f-strings, classes, integers, booleans, grammar, ranges, sets, slices, sorting and unary operators. It was frozen after reference checks and before running the target. Selection favored self-contained synchronous methods with supported assertion forms and bounded inputs. It omits module dependencies, frame inspection, dynamic compilation, finalizer timing and large range stress tests.

The [adapter](./__init__.py) parses each source and places the original method text in an isolated class. It includes the global binding needed by the dictionary comprehension methods. Module imports, other methods, decorators, inherited helpers and setup hooks are excluded. Recording and live comparison run the method twice on the reference. First a real `unittest.TestCase.debug()` must finish successfully. Then the [small assertion implementation](assertions.py) must finish with at least one successful check. Only the second form runs on dialectsh. Missing exception checks, skips and definitions with no execution cannot establish a reference pass.

The count measures calls to the selected assertion forms and excludes checks before an incomplete program failed. One dictionary method accounts for 24,619 of the 25,269 original reference checks. The extended selection contributes 2,214 checks. Measure coverage by methods. The shim uses Python equality and identity, truth tests, membership, exception matching and basic type tests. It omits unittest's detailed diagnostics. These results cover isolated methods and omit module-level interactions.

The whole scripts have no expected-output overrides, conditional skip markers or import dependencies. All suites use CPython as the oracle. MicroPython provides source programs. The sandbox mounts host files read-only and allows writes under the test scratch directory. Only run reviewed fixtures on a disposable test host.

## Known gaps

The original baseline requires all 223 CPython methods and 67 whole scripts to pass. The first extended comparison passed 271 of 331 methods. Its 60 failures included imaginary and byte literals, `locals()` in pattern matching, instance dictionaries and a reversed dictionary iterator after deletion, clear and reinsertion. Live and recorded comparisons yielded identical failure details. After the runtime fixes, the same selection passed 331 of 331 methods and all 2,214 assertions in both modes. The extended baseline now requires every method to pass. Replaying a prior 294-pass result against this baseline reports 37 regressions. The suites moved here from the earlier experimental branch on 2026-12-19; against a development build of dialectsh main (f521fb12) all 223 methods, 67 scripts and 331 extended methods pass, and the baselines were re-captured from that run.

## Update after review

Review upstream licence and file mappings, then verify every imported byte against the pinned source. Re-record only affected suites with `CPYTHON_REF` set. Both CPython selections depend on the same source manifest. All three suites depend on the adapter. When these shared inputs change, check unchanged selections for identical observation rows.

```sh
python3 -I tools/verify-origins.py --write-tables
./run.sh --record --suite python-cpython --suite python-micropython \
  --suite python-cpython-extended --summary results/python-record/summary.jsonl
for suite in python-cpython python-micropython python-cpython-extended; do
  python3 -I tools/write-golden-origins.py --suite "$suite"
done
python3 -I tools/verify-origins.py
python3 -I tools/selftest-python.py
```

For an intentional baseline change, repeat the corresponding raw golden comparison using the updated goldens and review every failure. A reference-only recording cannot establish a target baseline. To tighten the extended baseline, run

```sh
python3 -I tools/capture-baseline.py --summary results/python-extended/summary.jsonl \
  --binary ../dialectsh/proto/build/dialectsh --output golden/PYTHON-EXTENDED-BASELINE.json
```
