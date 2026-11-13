#!/usr/bin/env bash
set -euo pipefail
if [[ ${1:-} == --help || $# -lt 1 ]]; then
 echo 'verify-apk.sh APK [evidence-output-directory]'
 echo 'Requires ANDROID_HOME and Python 3. Validates APK metadata, signature, arm64 libraries, and actual FloatingX DEX code.'
 exit 0
fi
: "${ANDROID_HOME:?Set ANDROID_HOME to Android SDK}"
kit="$(cd "$(dirname "$0")/.." && pwd)"
apk="$(realpath "$1")"
out="${2:-$kit/evidence/apk-verification}"
mkdir -p "$out"
bt="${ANDROID_BUILD_TOOLS:-$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)}"
[[ -s $apk ]]
"$bt/aapt" dump badging "$apk" >"$out/badging.txt"
"$bt/aapt" dump xmltree "$apk" AndroidManifest.xml >"$out/manifest.txt"
"$bt/aapt" dump xmltree "$apk" res/xml/shortcuts.xml >"$out/shortcuts.txt"
"$bt/apksigner" verify --verbose --print-certs --min-sdk-version 26 "$apk" >"$out/signature.txt"
"$bt/zipalign" -c -v 4 "$apk" >"$out/zipalign.txt"
sha256sum "$apk" >"$out/SHA256.txt"
python3 "$(dirname "$0")/verify-dex.py" "$apk" "$bt/dexdump" "$out/FxWindowContainer-setContentVisible.dex.txt"
python3 - "$apk" "$out" "$kit/deliverables/SIGNING-CERT-SHA256.txt" <<'PY'
import pathlib,re,sys,zipfile,json
apk,out,cert=sys.argv[1:];out=pathlib.Path(out)
b=(out/'badging.txt').read_text();m=(out/'manifest.txt').read_text();s=(out/'signature.txt').read_text()
assert "package: name='me.rerere.rikkahub.debug'" in b, 'Wrong package'
api=int(re.search(r"sdkVersion:'(\d+)'",b)[1]);assert api<=30, 'Android 11 incompatible minSdk'
assert "versionCode='197'" in b and "versionName='3.2.0'" in b, 'Wrong version'
assert 'PhoneUseAccessibilityService' in m, 'Phone Use service missing'
assert 'android.permission.BIND_ACCESSIBILITY_SERVICE' in m, 'Phone Use service permission missing'
assert 'sharedUserId' not in m, 'Unexpected shared UID'
assert 'android.permission.SYSTEM_ALERT_WINDOW' in m, 'Overlay permission missing'
auth=re.findall(r'android:authorities[^\n]*="([^"]+)"',m)
assert auth and all(a.startswith('me.rerere.rikkahub.debug.') for a in auth), auth
sig=re.search(r'certificate SHA-256 digest: (\w+)',s)[1].lower()
assert pathlib.Path(cert).is_file(), 'Expected signing fingerprint file is missing'
assert sig==pathlib.Path(cert).read_text().strip().lower().replace(':',''), 'Signing identity changed'
with zipfile.ZipFile(apk) as z:
 assert z.testzip() is None
 libs=[n for n in z.namelist() if n.startswith('lib/arm64-v8a/') and n.endswith('.so')]
 assert libs, 'No arm64 native libraries'
result={'apk':pathlib.Path(apk).name,'size_bytes':pathlib.Path(apk).stat().st_size,'package':'me.rerere.rikkahub.debug','minSdk':api,'arm64_libraries':libs,'provider_authorities':auth,'signer_sha256':sig,'static_apk_verified':True,'real_device_test':'REAL_DEVICE_TEST_PENDING'}
(out/'verification.json').write_text(json.dumps(result,indent=2));print(json.dumps(result,ensure_ascii=False))
PY
