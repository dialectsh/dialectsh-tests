#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Copy the own differential fixtures from a dialectsh source checkout into harness/.

The dialectsh tree's proto/t holds the authoritative copies of the own (MIT) bash, zsh, make, ninja, task, just and nu
fixtures; this repository mirrors them so that CI needs only this checkout. Files are copied byte for byte, with two
exceptions, both listed by --check: a case file whose name carries a development label is renamed (RENAMES), and a
comment line that names a development tool, a date or an internal document is reworded (scrub). Behaviour, line
numbers and every non-comment byte stay as in the source. Re-record the affected goldens after a sync.

usage: python3 -I tools/sync-own-cases.py --from /path/to/dialectsh [--check]
"""
import argparse, pathlib, re, runpy, shutil, sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
H = ROOT / 'harness'

# (source under proto/t, destination under harness, glob); a directory tree is mirrored as a whole
TREES = [
    ('bash/cases', 'bash/cases', '*.sh'),
    ('zsh/cases', 'zsh/cases', '*.zsh'),
    ('make/cases', 'make/cases', '*.mk'),
    ('ninja/cases', 'ninja/cases', '*.sh'),
    ('task/cases', 'task/cases', '**/*'),
    ('just/features', 'just/features', '*'),
    ('just/errors', 'just/errors', '*'),
    ('just/cli', 'just/cli', '*'),
    ('just/unsupported', 'just/unsupported', '*'),
]
FILES = [('nu/cases.src', 'nu/cases.src'), ('nu/diff.src', 'nu/diff.src'), ('table/nu-cases.txt', 'nu/table-cases.txt')]

# The words to keep out of public comments are the release gate's own rules, read from the source checkout
# (tools/release/check-export.py), so this repository does not have to spell them out.
RULES = ('agent', 'development-date', 'internal-review', 'private-project', 'round', 'wave', 'finding-id')
def load_rules(src):
    gate = src / 'tools/release/check-export.py'
    if not gate.is_file():
        raise SystemExit('no release gate at ' + str(gate) + ': --from must be a dialectsh development checkout')
    rules = runpy.run_path(str(gate))['rules']()
    # plus a job label: an upper-case letter, a digit, a hyphen and a lower-case name, with an optional /item
    return [rules[r] for r in RULES] + [re.compile(r'\b[A-Z][0-9]-[a-z][a-z0-9-]*(?:/[A-Z]?[0-9]+)?:?')]

def rename(name, rules):
    # a development label at the front or in the middle of a case name becomes "audit"
    stem, dot, ext = name.partition('.')
    out = []
    for x in stem.split('-'):
        word = x.rstrip('0123456789')
        out.append('audit' + x[len(word):] if word and rules[0].fullmatch(word) else x)
    return '-'.join(out) + dot + ext

COMMENT = re.compile(r'^(\s*#)(.*)$')
def scrub_line(line, rules):
    m = COMMENT.match(line)
    if not m or not any(r.search(m.group(2)) for r in rules):
        return line
    text = m.group(2)
    # a parenthesised aside that cites one goes whole; elsewhere the cited word (and a path after it) goes
    text = re.sub(r'\s*\([^()]*\)', lambda g: '' if any(r.search(g.group()) for r in rules) else g.group(), text)
    for r in rules:
        text = re.sub(r'(?:' + r.pattern + r')\S*', '', text, flags=r.flags)
    text = re.sub(r'\(\s*[,;:]?\s*\)', '', text)
    text = re.sub(r'  +', ' ', text).rstrip()
    text = re.sub(r'^\s*[,;:]\s*', ' ', text)
    return m.group(1) + text

def scrub(data, rules):
    try:
        text = data.decode('utf-8')
    except UnicodeDecodeError:
        return data
    lines = text.split('\n')
    out = [scrub_line(l, rules) for l in lines]
    # nu feature labels: a work-package tag such as #wp-g is a plain group name here
    out = [re.sub(r'^#wp-([a-z0-9-]+)$', r'#more-\1', l) for l in out]
    return '\n'.join(out).encode('utf-8')

def plan(src, rules):
    t = src / 'proto/t'
    items = []
    for s, d, g in TREES:
        for f in sorted((t / s).glob(g)):
            if f.is_file():
                rel = f.relative_to(t / s)
                items.append((f, H / d / rel.parent / rename(rel.name, rules)))
    for s, d in FILES:
        items.append((t / s, H / d))
    return items

def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('--from', dest='src', required=True, type=pathlib.Path)
    p.add_argument('--check', action='store_true', help='report differences, change nothing')
    a = p.parse_args()
    src = a.src.resolve()
    rules = load_rules(src)
    items = plan(src, rules)
    wanted = {dst for _, dst in items}
    changed = []
    for src, dst in items:
        data = scrub(src.read_bytes(), rules)
        if data != src.read_bytes() or dst.name != src.name:
            print('reworded' if dst.name == src.name else 'renamed', src.name, '->', dst.relative_to(ROOT), file=sys.stderr)
        if not dst.exists() or dst.read_bytes() != data:
            changed.append(dst)
            if not a.check:
                dst.parent.mkdir(parents=True, exist_ok=True)
                dst.write_bytes(data)
                shutil.copymode(src, dst)
    stale = []
    for s, d, g in TREES:
        for f in sorted((H / d).glob(g)):
            if f.is_file() and f not in wanted:
                stale.append(f)
                if not a.check:
                    f.unlink()
    for f in changed:
        print('update', f.relative_to(ROOT))
    for f in stale:
        print('remove', f.relative_to(ROOT))
    return 1 if a.check and (changed or stale) else 0

sys.exit(main())
