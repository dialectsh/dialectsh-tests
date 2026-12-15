#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Convert vendored POSIX-sh-relevant test suites into one JSONL manifest.

Run:  python3 -I tests/posix/convert.py [--out tests/posix/manifest.jsonl]

Sources (all under third_party/tests/, read only):
  freebsd-sh  bin/sh/tests/<dir>/NAME.N  (N = expected exit status; NAME.N.stdout/.stderr)
  oils-spec   spec/*.test.sh             (#### cases; per-shell variants flattened to dash)
  mksh        check.t                    (name:/stdin:/expected-stdout: ... --- records)

Manifest record fields:
  id, suite, file, name, script, mode ("file": script written to script.sh and passed
  as last argument; "stdin": script fed on the shell's stdin), args, stdin (data for
  file mode, else null), env (dict, extra), files (list of {kind,mode,path,data,target}),
  expected_stdout (str|null = unchecked), expected_stdout_pattern (regex|null),
  expected_stderr (informational, never compared), expected_exit (int|null),
  exit_cmp ([op,n]|null), tags, variant (which per-shell expectation was used),
  excluded (bool), reason (str|null), contested (bool, set by mark_contested.py).
Strings are decoded as UTF-8 with surrogateescape (raw octets survive JSON round trip).
"""
import argparse, json, os, re, sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
TP = ROOT


def rd(path):
    with open(path, 'rb') as f:
        return f.read().decode('utf-8', 'surrogateescape')


# ------------------------------------------------------------------ tags
TAG_RES = [
    ('pipeline', r'(?<![|&])\|(?!\|)|\bpipefail\b'),
    ('heredoc', r'<<-?\s*[\\\'"A-Za-z_]'),
    ('expansion', r'\$\{|\$\(|\$[A-Za-z_@*#?$!0-9-]|\bIFS\b|(^|[\s=:])~|`'),
    ('arith', r'\$\(\(|\(\(|\bexpr\b|\blet\b'),
    ('errexit', r'\bset\s+-[a-zA-Z]*e|errexit|\bset\s+-o\s+errexit'),
    ('trap', r'\btrap\b'),
    ('job', r'&\s*($|[;)])|\bwait\b|\bjobs\b|\bfg\b|\bbg\b|\bkill\b|\bset\s+-[a-zA-Z]*m'),
    ('eval', r'\beval\b|(^|[;&|(]\s*|\s)\.\s+[^\s]|\bsource\b|\bexec\b'),
    ('glob', r'\bglob|[*?]\S*\.|\[[a-z0-9^!-]+\]|/\*|\bset\s+-[a-zA-Z]*f'),
    ('redir', r'(^|[\s;&|(])[0-9]*(>>?|<>?|>\||[<>]&)\s*[^\s=]|exec\s+[0-9]*[<>]'),
    ('func', r'\b\w+\s*\(\)|\bfunction\b|\breturn\b'),
    ('quoting', r'[\'"\\]'),
    ('getopts', r'\bgetopts\b'),
    ('cmdsub', r'\$\(|`'),
    ('case', r'\bcase\b.*\bin\b'),
    ('loop', r'\b(for|while|until)\b'),
    ('subshell', r'(^|[;&|]\s*)\(|\)\s*$'),
    ('read', r'\bread\b'),
    ('printf', r'\bprintf\b'),
    ('alias', r'\balias\b'),
    ('test', r'(^|[\s;&|!(])\[\s|\btest\b'),
    ('set', r'\bset\b|\bshift\b|\bunset\b|\bexport\b|\breadonly\b|\blocal\b'),
    ('cd', r'\bcd\b|\bpwd\b'),
]
TAG_CRES = [(t, re.compile(r, re.M)) for t, r in TAG_RES]
NAME_TAGS = [
    ('here', 'heredoc'), ('redir', 'redir'), ('glob', 'glob'), ('arith', 'arith'),
    ('errexit', 'errexit'), ('set-e', 'errexit'), ('trap', 'trap'), ('getopts', 'getopts'),
    ('quote', 'quoting'), ('pipeline', 'pipeline'), ('word', 'expansion'), ('var-', 'expansion'),
    ('tilde', 'expansion'), ('command-sub', 'cmdsub'), ('func', 'func'), ('background', 'job'),
    ('alias', 'alias'), ('case', 'case'), ('loop', 'loop'), ('subshell', 'subshell'),
    ('eval', 'eval'), ('printf', 'printf'), ('read', 'read'), ('kill', 'job'), ('wait', 'job'),
    ('cd', 'cd'), ('alias', 'alias'),
]


def tags_for(script, fname='', extra=()):
    tags = {t for t, rx in TAG_CRES if rx.search(script)}
    base = fname.lower()
    for key, t in NAME_TAGS:
        if key in base:
            tags.add(t)
    tags.update(extra)
    return sorted(tags)


def rec(**kw):
    d = dict(id=None, suite=None, file=None, name=None, script='', mode='stdin', args=[],
             stdin=None, env={}, files=[], expected_stdout=None, expected_stdout_pattern=None,
             expected_stderr=None, expected_exit=0, exit_cmp=None, tags=[], variant='default',
             excluded=False, reason=None, contested=False)
    d.update(kw)
    return d


# ------------------------------------------------------------------ FreeBSD
def conv_freebsd():
    base = os.path.join(TP, 'freebsd-sh', 'bin', 'sh', 'tests')
    out = []
    for d in sorted(os.listdir(base)):
        dp = os.path.join(base, d)
        if not os.path.isdir(dp):
            continue
        for fn in sorted(os.listdir(dp)):
            m = re.fullmatch(r'(.+)\.(\d+)', fn)
            if not m:
                continue
            p = os.path.join(dp, fn)
            script = rd(p)
            so = os.path.join(dp, fn + '.stdout')
            se = os.path.join(dp, fn + '.stderr')
            r = rec(id='freebsd/%s/%s' % (d, fn), suite='freebsd', file='%s/%s' % (d, fn),
                    name=fn, script=script, mode='file', stdin='',
                    expected_stdout=rd(so) if os.path.exists(so) else None,
                    expected_stderr=rd(se) if os.path.exists(se) else None,
                    expected_exit=int(m.group(2)),
                    tags=tags_for(script, d + '-' + fn))
            if d == 'set-e':
                r['tags'] = sorted(set(r['tags']) | {'errexit'})
            out.append(r)
    return out


# ------------------------------------------------------------------ Oils
KV_RE = re.compile(r'''[#][#]\s+(?:(OK(?:-\d)?|BUG(?:-\d)?|N-I)\s+([\w+/]+)\s+)?([\w\-]+):\s*(.*)''', re.S)
END_RE = re.compile(r'[#][#]\s+END')
OILS_PICK = ('dash', 'ash')           # shells whose expectation we flatten to, in order


def oils_lex(text):
    """Yield (kind, item) like sh_spec.py's tokenizer, over `text` lines."""
    lines = text.splitlines(True)
    return lines


class OilsParser:
    def __init__(self, text):
        self.lines = text.splitlines(True)
        self.i = 0
        self.tok = None

    def classify(self, line, raw):
        if not line:
            return ('EOF', None)
        if not raw and not line.strip():
            return None
        if line.startswith('####'):
            return ('CASE', line[4:].strip())
        m = KV_RE.match(line)
        if m:
            q, sh, name, val = m.groups()
            val = val.rstrip('\n')
            if name in ('stdout', 'stderr'):
                val += '\n'
            kind = 'KVM' if name in ('STDOUT', 'STDERR') else 'KV'
            return (kind, (q, sh, name, val))
        if END_RE.match(line):
            return ('END', None)
        if line.startswith('##'):
            raise ValueError('bad ## line %r' % line)
        if line.lstrip().startswith('#'):
            return None
        return ('LINE', line)

    def next(self, raw=False):
        while True:
            line = self.lines[self.i] if self.i < len(self.lines) else ''
            self.i += 1
            t = self.classify(line, raw)
            if t is not None:
                self.tok = t
                return t


def oils_parse(text):
    p = OilsParser(text)
    p.next()
    meta = {}
    while p.tok[0] == 'KV':
        q, sh, name, val = p.tok[1]
        meta[name] = val
        p.next()
    cases = []

    def parse_kv(case):
        while True:
            kind, item = p.tok
            if kind == 'KVM':
                q, sh, name, _ = item
                vals = []
                while True:
                    p.next(raw=True)
                    if p.tok[0] != 'LINE':
                        break
                    vals.append(p.tok[1])
                add(case, q, sh, name.lower(), ''.join(vals))
                if p.tok[0] == 'END':
                    p.next()
            elif kind == 'KV':
                q, sh, name, val = item
                add(case, q, sh, name, val)
                p.next()
            else:
                return

    def add(case, q, sh, name, val):
        if q:
            for s in sh.split('/'):
                case.setdefault('_sh', {}).setdefault(s, {'q': q})[name] = val
        else:
            case[name] = val

    while p.tok[0] != 'EOF':
        if p.tok[0] != 'CASE':
            raise ValueError('expected #### got %r' % (p.tok,))
        line_no = p.i
        case = {'desc': p.tok[1], 'line': line_no}
        p.next()
        parse_kv(case)
        if 'code' not in case:
            if p.tok[0] != 'LINE':
                raise ValueError('expected code after %r' % case['desc'])
            code = []
            while p.tok[0] == 'LINE':
                code.append(p.tok[1])
                p.next(raw=True)
            case['code'] = ''.join(code)
            parse_kv(case)
        cases.append(case)
    return meta, cases


def jstr(v):
    return json.loads(v)


def oils_expect(case, key):
    """Return (value|None, variant). Prefer dash/ash qualified, else default."""
    sh = case.get('_sh', {})
    for s in OILS_PICK:
        d = sh.get(s)
        if d is not None and (key in d or key + '-json' in d):
            if d['q'].startswith('BUG') and (key in case or key + '-json' in case):
                continue          # dash is known-buggy here: keep the ideal/default value
            v = jstr(d[key + '-json']) if key + '-json' in d else d[key]
            return v, s + ':' + d['q']
    if key + '-json' in case:
        return jstr(case[key + '-json']), 'default'
    if key in case:
        return case[key], 'default'
    return None, 'default'


def conv_oils():
    sd = os.path.join(TP, 'oils-spec', 'spec')
    out = []
    for fn in sorted(os.listdir(sd)):
        if not fn.endswith('.test.sh') or fn.startswith('ysh-') or fn.startswith('hay'):
            continue
        text = rd(os.path.join(sd, fn))
        meta, cases = oils_parse(text)
        shells = meta.get('compare_shells', '').split()
        if not any(s in ('dash', 'ash') for s in shells):
            continue
        stem = fn[:-len('.test.sh')]
        for n, c in enumerate(cases, 1):
            so, v1 = oils_expect(c, 'stdout')
            se, v2 = oils_expect(c, 'stderr')
            st, v3 = oils_expect(c, 'status')
            variants = [v for v in (v1, v2, v3) if v != 'default']
            code = c['code']
            r = rec(id='oils/%s/%04d' % (stem, n), suite='oils', file=fn, name=c['desc'],
                    script=code, mode='stdin', expected_stdout=so, expected_stderr=se,
                    expected_exit=int(st) if st is not None else 0,
                    tags=tags_for(code, stem),
                    variant=variants[0] if variants else 'default')
            if any(v.endswith(':N-I') for v in variants):
                r['tags'] = sorted(set(r['tags']) | {'dash-not-implemented'})
                r['excluded'] = True
                r['reason'] = 'dash/ash marked N-I (extension beyond POSIX sh)'
            out.append(r)
    return out


# ------------------------------------------------------------------ mksh
ACTIVE_CATS = {'shell:legacy-no', 'shell:ebcdic-no', 'shell:textmode-no', 'os:linux', 'int:64',
               'have:select:1'}
MULTI = {'description', 'stdin', 'script', 'expected-stdout', 'expected-stdout-pattern',
         'expected-stderr', 'expected-stderr-pattern', 'perl-setup', 'perl-cleanup',
         'file-setup', 'file-result', 'category', 'info-pre', 'info-post'}
FIELDS = {'arguments', 'env-setup'}


def mksh_records(text):
    recs, cur, tag = [], {}, None
    for line in text.split('\n'):
        if tag is None and (not line.strip() or line.startswith('#')):
            continue
        if line == '---':
            recs.append(cur)
            cur, tag = {}, None
            continue
        if line.startswith('\t'):
            if tag is None:
                continue
            cur[tag][-1][1].append(line[1:])
            continue
        if not line.strip():
            # blank line inside a record: tolerate (multi-line values end at next tag)
            continue
        m = re.match(r'([a-z-]+):\s?(.*)$', line)
        if not m:
            continue
        tag = m.group(1)
        cur.setdefault(tag, []).append((m.group(2), []))
    return recs


def mval(entries, multi):
    """Value of (first-line, continuation lines) per check.pl flags."""
    first, cont = entries
    first = first.strip()
    if not multi:
        return first
    if first == '':
        return ''.join(l + '\n' for l in cont)
    if first == '!':
        v = ''.join(l + '\n' for l in cont)
        return v[:-1] if v.endswith('\n') else v
    return first + ''.join('\n' + l for l in cont)


def conv_mksh():
    text = rd(os.path.join(TP, 'mksh', 'check.t'))
    out, seen = [], {}
    for k, rc in enumerate(mksh_records(text), 1):
        if 'name' not in rc:
            continue
        name = rc['name'][0][0].strip()
        seen[name] = seen.get(name, 0) + 1

        def get(tag):
            return mval(rc[tag][0], tag in MULTI) if tag in rc else None
        reasons = []
        stdin = get('stdin')
        script = get('script')
        if script is not None:
            mode, body, sin = 'file', script, stdin
        else:
            mode, body, sin = 'stdin', stdin if stdin is not None else '', None
        args = []
        if 'arguments' in rc:
            a = get('arguments')
            if a:
                args = a[1:].split(a[0])
                if args and args[-1] == '':
                    args.pop()
        env = {}
        envrm = []
        if 'env-setup' in rc:
            e = get('env-setup')
            if e:
                for f in e[1:].split(e[0]):
                    if not f:
                        continue
                    if '=' in f:
                        kk, vv = f.split('=', 1)
                        env[kk] = vv.replace('@utflocale@', 'C.UTF-8')
                    else:
                        envrm.append(f)
        files = []
        for first, cont in rc.get('file-setup', []):
            m = re.match(r'(!?)(file|dir|symlink)\s+(\S+)\s+"((?:[^"\\]|\\.)*)"\s*$', first.strip())
            if not m:
                reasons.append('unparsed file-setup')
                continue
            data = ''.join(l + '\n' for l in cont)
            if m.group(1) == '!' and data.endswith('\n'):
                data = data[:-1]
            files.append(dict(kind=m.group(2), mode=m.group(3), path=m.group(4), data=data))
        ex = get('expected-exit')
        exit_ = 0
        cmp_ = None
        if ex is not None:
            mm = re.fullmatch(r'\s*(\d+)\s*', ex)
            if mm:
                exit_ = int(mm.group(1))
            else:
                mm = re.fullmatch(r'\s*e\s*(==|!=|>=|<=|>|<)\s*(\d+)\s*', ex)
                if mm:
                    exit_, cmp_ = None, [mm.group(1), int(mm.group(2))]
                else:
                    exit_ = None
                    reasons.append('exit expr %r' % ex)
        cats = get('category')
        if cats:
            for c in [x.strip() for x in cats.split(',') if x.strip()]:
                neg = c.startswith('!')
                c2 = c[1:] if neg else c
                if neg == (c2 in ACTIVE_CATS):
                    reasons.append('category %s' % c)
        if get('need-ctty') == 'yes':
            reasons.append('needs controlling tty')
        if 'perl-setup' in rc or 'perl-cleanup' in rc:
            reasons.append('perl-setup')
        if 'file-result' in rc:
            reasons.append('file-result')
        if get('expected-fail') == 'yes':
            reasons.append('expected-fail')
        if get('need-pass') == 'no':
            reasons.append('need-pass: no')
        pat = get('expected-stdout-pattern')
        so = get('expected-stdout')
        if so is None and pat is None:
            so = ''           # check.pl: default is to expect no output
        spat = get('expected-stderr-pattern')
        se = get('expected-stderr')
        r = rec(id='mksh/%04d/%s' % (k, name), suite='mksh', file='check.t', name=name,
                script=body, mode=mode, args=args, stdin=sin, env=env, files=files,
                expected_stdout=None if pat is not None else so,
                expected_stdout_pattern=pat, expected_stderr=se if se is not None else (('pattern:' + spat) if spat else None),
                expected_exit=exit_, exit_cmp=cmp_,
                tags=tags_for(body, name), excluded=bool(reasons),
                reason='; '.join(reasons) or None)
        if envrm:
            r['env_unset'] = envrm
        out.append(r)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=os.path.join(ROOT, 'golden', 'posix', 'manifest.jsonl'))
    a = ap.parse_args()
    recs = conv_freebsd() + conv_oils() + conv_mksh()
    ids = set()
    for r in recs:
        assert r['id'] not in ids, r['id']
        ids.add(r['id'])
    with open(a.out, 'w', encoding='utf-8', newline='\n') as f:
        for r in recs:
            f.write(json.dumps(r, ensure_ascii=True, sort_keys=True) + '\n')
    from collections import Counter
    c = Counter(r['suite'] for r in recs)
    ex = Counter(r['suite'] for r in recs if r['excluded'])
    for s in sorted(c):
        print('%-8s %5d cases, %4d excluded' % (s, c[s], ex[s]))
    print('total', len(recs))


if __name__ == '__main__':
    main()
