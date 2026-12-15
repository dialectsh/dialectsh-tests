#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Regression checks for the new adapters: real isolation, argv[0], parsing and tree semantics."""
import base64, json, os, pathlib, shutil, sys, tempfile
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]/'harness'))
import more_suites as m

with tempfile.TemporaryDirectory(prefix='selftest-more-',dir=m.TMP) as td:
    work=pathlib.Path(td)/'work';work.mkdir()
    # An untrusted extraction must not be able to overwrite another case or the copied binary.
    outside=m.TMP/'selftest-more-protected';outside.write_text('unchanged')
    try:
        p=m.run(['/usr/bin/bash','-c','printf changed > "$1"','test',outside],work)
        assert p['rc']!=0 and outside.read_text()=='unchanged'
    finally:outside.unlink()
    # Symlink targets remain literals; hardlink topology and permission bits are compared.
    tree=work/'tree';tree.mkdir();(tree/'a').write_bytes(b'content');os.link(tree/'a',tree/'b');(tree/'link').symlink_to('/nonexistent')
    (tree/'private').mkdir();(tree/'private/data').write_text('kept');(tree/'private').chmod(0)
    r=m.manifest(tree);assert r['b']['hardlink']=='a' and r['link']['target']=='/nonexistent' and 'private/data' in r
    assert r['private']['mode']==0;(tree/'private').chmod(0o700)
    # Escaped double quotes in a Bats title must still select exactly one case.
    hexdump=[c for c in m.cases('busybox-fixes') if c['applet']=='hexdump']
    assert len(hexdump)==1 and '"%u"' in hexdump[0]['id']
    observed=m.execute('busybox-fixes',hexdump[0],'/usr/bin/bash',work/'bats',False)
    assert observed['assertions_total']==1
    # Missing tested applets cannot silently resolve to a system command.
    missing=work/'missing';missing.mkdir();_,path=m.links('/bin/true',['compat-no-such-applet'],missing,False)
    assert shutil.which('compat-no-such-applet',path=path) is None
    # Decode both upstream uu formats without executing their embedded filenames.
    uu=work/'fixture.uu';decoded=work/'decoded';uu.write_bytes(b'begin-base64 644 ../../ignored\n'+base64.b64encode(b'fixture')+b'\n====\n')
    m.decode_archive(uu,decoded);assert decoded.read_bytes()==b'fixture'
    # The target must see the applet name, including when a multicall executable is supplied.
    probe=work/'probe';probe.write_text('#!/bin/bash\n[ "${0##*/}" = tar ]\n');probe.chmod(0o755)
    linked=work/'linked';linked.mkdir();bindir,path=m.links(probe,['tar'],linked,True)
    assert m.run([bindir/'tar'],linked,{'PATH':path})['rc']==0
print('Additional adapter self-tests passed')
