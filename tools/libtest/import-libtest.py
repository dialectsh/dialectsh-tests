#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""(Re)create cpython-libtest/ from the CPython 3.13.18 release archive, byte-identically.

Usage: python3 -I tools/libtest/import-libtest.py ARCHIVE

ARCHIVE is a local Python-3.13.18.tar.xz; its SHA256 must equal the one pinned in cpython-language/ORIGIN.toml
(the same release the language tests come from). Only the paths in tools/libtest/SELECTION.txt are imported.
verify-origins.py --network re-fetches the archive and compares every file.
"""
import datetime, hashlib, importlib.util, json, pathlib, shutil, sys, tarfile, tempfile, tomllib

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('originlib', HERE.parent / 'originlib.py')
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
NAME = 'cpython-libtest'


def selection():
    out = []
    for line in (HERE / 'SELECTION.txt').read_text().splitlines():
        line = line.strip()
        if line and not line.startswith('#'):
            m.safe(m.ROOT, line); out.append(line)
    return out


def main(argv):
    if len(argv) != 1:
        sys.exit(__doc__.strip())
    archive = pathlib.Path(argv[0])
    pinned = tomllib.loads((m.ROOT / 'cpython-language' / 'ORIGIN.toml').read_text())
    if hashlib.sha256(archive.read_bytes()).hexdigest() != pinned['sha256']:
        sys.exit('archive SHA256 differs from cpython-language/ORIGIN.toml')
    out = m.ROOT / NAME
    old = tomllib.loads((out / 'ORIGIN.toml').read_text()) if (out / 'ORIGIN.toml').exists() else {}
    (m.ROOT / '.tmp').mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=m.ROOT / '.tmp') as td:
        tree = pathlib.Path(td) / 'tree'; tree.mkdir()
        with tarfile.open(archive) as tf:
            tf.extractall(tree, filter='data')
        roots = list(tree.iterdir())
        if len(roots) != 1 or not roots[0].is_dir():
            sys.exit('expected one archive root')
        src = roots[0]
        stage = pathlib.Path(td) / 'stage'; stage.mkdir(); imports = []
        for rel in selection():
            source = m.safe(src, rel)
            if not source.exists():
                sys.exit('missing upstream path ' + rel)
            files = [source] if source.is_file() else sorted(
                x for x in source.rglob('*') if x.is_file() and '__pycache__' not in x.parts)
            for f in files:
                r = f.relative_to(src).as_posix(); dst = m.safe(stage, r)
                dst.parent.mkdir(parents=True, exist_ok=True); shutil.copy2(f, dst)
                imports.append({'upstream': r, 'local': r})
        imports.sort(key=lambda x: x['local'])
        o = {
            'name': NAME,
            'upstream_git': pinned['upstream_git'],
            'url': pinned['url'],
            'sha256': pinned['sha256'],
            'ref': pinned['ref'],
            'commit': pinned['commit'],
            'commit_date': pinned['commit_date'],
            'license': 'PSF-2.0',
            'license_files': ['LICENSE'],
            'notes': ('CPython 3.13.18 Lib/test modules for the standard-library modules the experimental Python '
                      'frontend reimplements, with the helper modules and data files they load. Unmodified files. '
                      'They import test.support from our own MIT shim (tools/libtest/support), which the runner '
                      'stages next to them; CPython-internal facilities skip.'),
            'imported': old.get('imported', datetime.date.today().isoformat()),
            'excluded': ['All files outside these mappings, including CPython\'s own Lib/test/support package '
                         '(replaced by tools/libtest/support).',
                         'Per-module and per-test run exclusions are listed with reasons in tools/libtest/EXCLUDED.toml.'],
            'patches': [],
            'harnesses': ['ci/python-libtest.sh', 'tools/libtest/run-libtest.py', 'tools/libtest/support/'],
            'imports': imports,
        }
        (stage / 'ORIGIN.toml').write_text(m.dump(o))
        manifest = {x['local']: {'sha256': m.digest(stage / x['local']), 'target': '', 'type': 'file'} for x in imports}
        (stage / 'MANIFEST.json').write_text(json.dumps(manifest, indent=2, sort_keys=True) + '\n')
        if out.exists():
            shutil.rmtree(out)
        shutil.move(str(stage), str(out))
    for name, body in m.tables().items():
        (m.ROOT / name).write_text(body)
    print('Imported %s: %d files' % (NAME, len(imports)))


if __name__ == '__main__':
    main(sys.argv[1:])
