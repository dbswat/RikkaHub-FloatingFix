#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 2 ]]; then
  echo 'Usage: sign-apk.sh UNSIGNED_ARM64_APK NEW_SIGNED_APK' >&2
  exit 2
fi
: "${JAVA_HOME:?Set JAVA_HOME to JDK 21}"
: "${ANDROID_HOME:?Set ANDROID_HOME to Android SDK}"
: "${FLOATINGFIX_KEYSTORE:?Set the path to the original keystore}"
: "${FLOATINGFIX_PASSWORD_FILE:?Set the path to the original password file}"
kit="$(cd "$(dirname "$0")/.." && pwd)"
input="$(realpath "$1")"
output="$(realpath -m "$2")"
[[ -s $input && ! -e $output && ! -L $2 ]] || {
  echo 'Expected an existing input and a new output path.' >&2
  exit 1
}
umask 077
temp="$(mktemp -d "$(dirname "$output")/.floatingfix-sign.XXXXXX")"
trap 'rm -rf -- "$temp"' EXIT
bash "$kit/scripts/verify-apk.sh" --unsigned "$input" "$temp/unsigned-evidence"
bt="${ANDROID_BUILD_TOOLS:-$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)}"
# Read passwords via files. Only the public certificate fingerprint is compared.
actual="$("$JAVA_HOME/bin/keytool" -exportcert -keystore "$FLOATINGFIX_KEYSTORE" \
  -storepass:file "$FLOATINGFIX_PASSWORD_FILE" -alias rikkahub-floatingfix | sha256sum | cut -d' ' -f1)"
expected="$(tr -d '\r\n' <"$kit/deliverables/SIGNING-CERT-SHA256.txt")"
[[ $actual == "$expected" ]] || { echo 'Original signer fingerprint mismatch.' >&2; exit 1; }
# apksigner first tries the keystore password for the key when --key-pass is absent.
"$bt/apksigner" sign --ks "$FLOATINGFIX_KEYSTORE" --ks-key-alias rikkahub-floatingfix \
  --ks-pass "file:$FLOATINGFIX_PASSWORD_FILE" \
  --out "$temp/$(basename "$output")" "$input"
bash "$kit/scripts/verify-apk.sh" "$temp/$(basename "$output")" "$temp/signed-evidence"
mv -T -n -- "$temp/$(basename "$output")" "$output"
[[ ! -e $temp/$(basename "$output") ]] || { echo 'Output already exists.' >&2; exit 1; }
sha256sum "$output"
