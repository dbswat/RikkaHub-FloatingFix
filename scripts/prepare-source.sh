#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
[[ ! -e sources ]] || { echo 'sources already exists; stopped to preserve existing work'; exit 1; }
mkdir sources
python3 - <<'PYCODE'
import json,subprocess
from pathlib import Path
r=json.loads(Path('source/SOURCES.json').read_text())
for name,directory in [('RikkaHub','rikkahub'),('FloatingX','FloatingX')]:
 x=r[name];p='sources/'+directory
 subprocess.run(['git','init',p],check=True)
 subprocess.run(['git','-C',p,'remote','add','origin',x['repository']],check=True)
 subprocess.run(['git','-C',p,'fetch','--depth','1','origin',x['commit']],check=True)
 subprocess.run(['git','-C',p,'checkout','--detach','FETCH_HEAD'],check=True)
 assert subprocess.check_output(['git','-C',p,'rev-parse','HEAD'],text=True).strip()==x['commit']
subprocess.run(['git','-C','sources/rikkahub','submodule','update','--init','--recursive'],check=True)
for project,patch in [('FloatingX','FloatingFix.patch'),('FloatingX','FloatingX-Build-Integration.patch'),('rikkahub','RikkaHub-Integration.patch')]:
 subprocess.run(['git','-C','sources/'+project,'apply',str(Path('patches',patch).resolve())],check=True)
PYCODE
chmod +x sources/{rikkahub,FloatingX}/gradlew
mkdir -p patched-maven
echo 'Pinned patched source ready. No APK build was executed.'
