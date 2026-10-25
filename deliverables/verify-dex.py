#!/usr/bin/env python3
"""Inspect actual APK DEX code, not just a source tree or marker resource."""
import json, pathlib, re, shutil, subprocess, sys, tempfile, zipfile
apk, dexdump, out = sys.argv[1:]
target = 'Lcom/petterp/floatingx/system/container/FxWindowContainer;'
found = []
with tempfile.TemporaryDirectory() as d, zipfile.ZipFile(apk) as z:
    assert z.testzip() is None, 'APK ZIP CRC failure'
    for n in z.namelist():
        if not re.fullmatch(r'classes\d*\.dex', n):
            continue
        p = pathlib.Path(d)/n
        with z.open(n) as src, p.open('wb') as dst:
            shutil.copyfileobj(src,dst)
        proc = subprocess.Popen([dexdump,'-d',str(p)],stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,text=True,errors='replace')
        capture = False
        lines = []
        for line in proc.stdout:
            if 'Class descriptor' in line:
                if capture:
                    break
                capture = target in line
            if capture:
                lines.append(line)
        proc.stdout.close()
        if proc.poll() is None:
            proc.terminate()
        proc.wait()
        if lines:
            found.append((n,''.join(lines)))
assert len(found)==1, f'Expected exactly one FxWindowContainer class, found {len(found)}'
n,code = found[0]
start = re.search(r"name\s*:\s*'setContentVisible'",code)
assert start, 'setContentVisible missing'
method = code[start.start():]
end = re.search(r"\n\s+#\d+\s*:",method)
if end:
    method = method[:end.start()]
assert 'applyLayout:' in method or '.applyLayout' in method, 'Bootstrap call absent from packaged DEX'
assert 'positioned' in method and re.search(r'if-(?:eqz|nez)',method), 'Bootstrap guard absent'
pathlib.Path(out).write_text(f'DEX={n}\nCLASS={target}\n'+method)
print(json.dumps({'patched_dependency_in_apk':True,'dex':n,'class':target,'evidence':out}))
