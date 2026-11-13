#!/usr/bin/env bash
set -euo pipefail
if [[ ${1:-} == --help ]]; then
  echo 'Use from the extracted project root (sources/ and patched-maven/ alongside deliverables/).'
  echo 'Requires JDK 21, Android SDK, pnpm 11 and network access.'
  echo 'Set FLOATINGFIX_KEYSTORE and FLOATINGFIX_PASSWORD_FILE to your saved private signing files.'
  echo 'Optional: FLOATINGFIX_VERSION_CODE (default 197), RIKKA_GRADLE, FX_GRADLE, RUN_FX_TESTS=1, RUN_PHONE_TESTS=1.'
  exit 0
fi
kit="$(cd "$(dirname "$0")/.." && pwd)"
: "${JAVA_HOME:?Set JAVA_HOME to JDK 21}"
: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK}"
: "${FLOATINGFIX_KEYSTORE:?Set the path to the original FloatingFix keystore}"
: "${FLOATINGFIX_PASSWORD_FILE:?Set the path to the separately saved password file}"
[[ -f $FLOATINGFIX_KEYSTORE && -f $FLOATINGFIX_PASSWORD_FILE ]]
# Do not use shell tracing: signing passwords must not appear in logs.
export FLOATINGFIX_STORE_PASSWORD="$(cat "$FLOATINGFIX_PASSWORD_FILE")"
export FLOATINGFIX_KEY_PASSWORD="$FLOATINGFIX_STORE_PASSWORD"
trap 'unset FLOATINGFIX_STORE_PASSWORD FLOATINGFIX_KEY_PASSWORD' EXIT
signer_sha="$("$JAVA_HOME/bin/keytool" -exportcert -keystore "$FLOATINGFIX_KEYSTORE" \
  -storepass:env FLOATINGFIX_STORE_PASSWORD -alias rikkahub-floatingfix | sha256sum | cut -d' ' -f1)"
[[ $signer_sha == "$(tr -d '\r\n' <"$kit/deliverables/SIGNING-CERT-SHA256.txt")" ]] || {
  echo 'Signing identity mismatch; stopped before building.' >&2; exit 1;
}
mkdir -p "$kit/evidence" "$kit/patched-maven"
for src in FloatingX rikkahub; do
  printf 'sdk.dir=%s\n' "$ANDROID_HOME" >"$kit/sources/$src/local.properties"
done
fx="${FX_GRADLE:-$kit/sources/FloatingX/gradlew}"
rk="${RIKKA_GRADLE:-$kit/sources/rikkahub/gradlew}"
(cd "$kit/sources/FloatingX"
 "$fx" -PfloatingFixLibrariesOnly -PversionName=3.0.0 -PversionCode=1 \
   --no-daemon --max-workers="${GRADLE_WORKERS:-2}" \
   -Dorg.gradle.jvmargs='-Xmx2500m -Dfile.encoding=UTF-8' \
   -Pkotlin.compiler.execution.strategy=in-process \
   :floatingx-core:publishAllPublicationsToFloatingFixRepository \
   :floatingx-system:publishAllPublicationsToFloatingFixRepository \
   :floatingx-compose:publishAllPublicationsToFloatingFixRepository \
   :floatingx-app:publishAllPublicationsToFloatingFixRepository \
   :floatingx-scope:publishAllPublicationsToFloatingFixRepository
 if [[ ${RUN_FX_TESTS:-0} == 1 ]]; then
   "$fx" -PfloatingFixLibrariesOnly -PversionName=3.0.0 -PversionCode=1 \
     --no-daemon --max-workers=2 -Dorg.gradle.jvmargs='-Xmx2500m' \
     -Pkotlin.compiler.execution.strategy=in-process \
     -I "$kit/deliverables/test-network.init.gradle" \
     :floatingx-core:testDebugUnitTest :floatingx-system:testDebugUnitTest \
     :floatingx-compose:testDebugUnitTest :floatingx-app:testDebugUnitTest
 fi
) 2>&1 | tee "$kit/evidence/floatingx-rebuild.log"
(cd "$kit/sources/rikkahub/web-ui"; pnpm install --frozen-lockfile)
(cd "$kit/sources/rikkahub"
 "$rk" --no-daemon --no-configuration-cache --max-workers="${GRADLE_WORKERS:-2}" \
   -Dorg.gradle.jvmargs='-Xmx4g -Dfile.encoding=UTF-8' \
   -Pkotlin.compiler.execution.strategy=in-process assembleGithubDebug
 if [[ ${RUN_PHONE_TESTS:-0} == 1 ]]; then
   "$rk" --no-daemon --no-configuration-cache --max-workers=2 \
     -Dorg.gradle.jvmargs='-Xmx4g' -Pkotlin.compiler.execution.strategy=in-process \
     :app:testGithubDebugUnitTest \
     --tests '*PhoneUseToolTest' --tests '*ChatFloatingTrackerTest' --tests '*FloatingChatUiStateTest'
 fi
 "$rk" --no-daemon --no-configuration-cache --max-workers=2 \
   -I "$kit/deliverables/dependency-evidence.init.gradle" \
   :app:floatingFixDependencyEvidence :app:dependencyInsight --configuration githubDebugRuntimeClasspath --dependency floatingx
) 2>&1 | tee "$kit/evidence/rikkahub-rebuild.log"
echo "APKs: $kit/sources/rikkahub/app/build/outputs/apk/github/debug/"
echo 'Run verify-apk.sh on the actual arm64-v8a output; no device installation is performed.'
