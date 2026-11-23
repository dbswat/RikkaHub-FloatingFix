#!/usr/bin/env bash
set -euo pipefail
if [[ ${1:-} == --help ]]; then
 echo 'verify-apk.sh [--unsigned] APK [evidence-output-directory]'
 echo 'Requires ANDROID_HOME and Python 3. Validates APK metadata, signature, arm64 libraries, and actual FloatingX DEX code.'
 exit 0
fi
[[ $# -ge 1 ]] || { echo "Provide an APK (see --help)." >&2; exit 2; }
mode=signed
if [[ $1 == --unsigned ]]; then
 mode=unsigned
 shift
fi
[[ $# -ge 1 && $# -le 2 ]] || exit 2
: "${ANDROID_HOME:?Set ANDROID_HOME to Android SDK}"
kit="$(cd "$(dirname "$0")/.." && pwd)"
apk="$(realpath "$1")"
out="${2:-$kit/evidence/apk-verification}"
mkdir -p "$out"
bt="${ANDROID_BUILD_TOOLS:-$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)}"
[[ -s $apk ]]
"$bt/aapt2" dump badging "$apk" >"$out/badging.txt"
"$bt/aapt2" dump xmltree --file AndroidManifest.xml "$apk" >"$out/manifest.txt"
"$bt/aapt2" dump xmltree --file res/xml/shortcuts.xml "$apk" >"$out/shortcuts.txt"
"$bt/aapt2" dump xmltree --file res/xml/phone_use_accessibility.xml "$apk" >"$out/accessibility.txt"
if [[ $mode == signed ]]; then
 "$bt/apksigner" verify --verbose --print-certs --min-sdk-version 26 "$apk" >"$out/signature.txt"
else
 rm -f -- "$out/signature.txt"
fi
"$bt/zipalign" -c -P 16 -v 4 "$apk" >"$out/zipalign.txt"
sha256sum "$apk" >"$out/SHA256.txt"
python3 "$(dirname "$0")/verify-dex.py" "$apk" "$bt/dexdump" "$out/FxWindowContainer-setContentVisible.dex.txt"
python3 - "$apk" "$out" "$kit/deliverables/SIGNING-CERT-SHA256.txt" "$mode" <<'PY'
import pathlib,re,sys,zipfile,json
apk,out,cert,mode=sys.argv[1:];out=pathlib.Path(out)
b=(out/'badging.txt').read_text();m=(out/'manifest.txt').read_text()
assert "package: name='me.rerere.rikkahub.debug'" in b, 'Wrong package'
api=int(re.search(r"minSdkVersion:'(\d+)'",b)[1]);assert api<=30, 'Android 11 incompatible minSdk'
version_code=int(re.search(r"versionCode='(\d+)'",b)[1])
assert version_code>=199 and "versionName='3.3.1'" in b, 'Wrong version'
assert "targetSdkVersion:'37'" in b, 'Wrong target SDK'
assert 'PhoneUseAccessibilityService' in m, 'Phone Use service missing'
assert 'android.permission.BIND_ACCESSIBILITY_SERVICE' in m, 'Phone Use service permission missing'
assert 'sharedUserId' not in m, 'Unexpected shared UID'
assert 'android.permission.SYSTEM_ALERT_WINDOW' in m, 'Overlay permission missing'
accessibility=(out/'accessibility.txt').read_text()
for capability in ('canRetrieveWindowContent', 'canPerformGestures', 'canTakeScreenshot'):
 assert re.search(fr'{capability}[^\n]*=true\b',accessibility), f'Missing Phone Use capability: {capability}'
auth=re.findall(r'android:authorities[^\n]*="([^"]+)"',m)
assert auth and all(a.startswith('me.rerere.rikkahub.debug.') for a in auth), auth
sig=None
if mode=='signed':
 s=(out/'signature.txt').read_text()
 signers=re.findall(r'^Signer #\d+ certificate SHA-256 digest: ([0-9a-fA-F]+)$',s,re.M)
 assert len(signers)==1, 'Expected exactly one signer'
 sig=signers[0].lower()
 assert sig==pathlib.Path(cert).read_text().strip().lower(), 'Signing identity changed'
with zipfile.ZipFile(apk) as z:
 assert z.testzip() is None
 libs=[n for n in z.namelist() if n.startswith('lib/') and n.endswith('.so')]
 assert libs and {n.split('/')[1] for n in libs}=={'arm64-v8a'}, 'Expected an arm64-only APK'
 assert (out/'shortcuts.txt').read_text().count('="me.rerere.rikkahub.debug"')==3, 'Shortcut package mismatch'
result={'apk':pathlib.Path(apk).name,'size_bytes':pathlib.Path(apk).stat().st_size,'package':'me.rerere.rikkahub.debug','versionName':'3.3.1','versionCode':version_code,'minSdk':api,'arm64_libraries':libs,'provider_authorities':auth,'signer_sha256':sig,'static_apk_verified':True,'original_signer_verified':mode=='signed','real_device_test':'NOT_RUN'}
(out/'verification.json').write_text(json.dumps(result,indent=2));print(json.dumps(result,ensure_ascii=False))
PY
