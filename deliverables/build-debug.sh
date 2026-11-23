#!/usr/bin/env bash
set -euo pipefail
if [[ ${1:-} == --help ]]; then
  echo 'Use from the extracted project root (sources/ and patched-maven/ alongside deliverables/).'
  echo 'Requires JDK 21, Android SDK, pnpm 11 and network access.'
  echo 'Produces unsigned APKs. Use scripts/sign-apk.sh in the protected signing environment.'
  echo 'Optional: FLOATINGFIX_VERSION_CODE (default 199), RIKKA_GRADLE, FX_GRADLE, RUN_FX_TESTS=1, RUN_PHONE_TESTS=1.'
  exit 0
fi
kit="$(cd "$(dirname "$0")/.." && pwd)"
: "${JAVA_HOME:?Set JAVA_HOME to JDK 21}"
: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK}"
version_code="${FLOATINGFIX_VERSION_CODE:-199}"
[[ $version_code =~ ^[1-9][0-9]{2,8}$ && $version_code -ge 199 ]] || {
  echo 'FLOATINGFIX_VERSION_CODE must be at least 199.' >&2
  exit 1
}
export FLOATINGFIX_VERSION_CODE="$version_code"
mkdir -p "$kit/evidence" "$kit/patched-maven"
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
     --no-daemon --max-workers="${GRADLE_WORKERS:-2}" -Dorg.gradle.jvmargs='-Xmx2500m' \
     -Pkotlin.compiler.execution.strategy=in-process \
     -I "$kit/deliverables/test-network.init.gradle" \
     :floatingx-core:testDebugUnitTest :floatingx-system:testDebugUnitTest \
     :floatingx-compose:testDebugUnitTest :floatingx-app:testDebugUnitTest
 fi
) 2>&1 | tee "$kit/evidence/floatingx-rebuild.log"
(cd "$kit/sources/rikkahub/web-ui"; pnpm install --frozen-lockfile)
(cd "$kit/sources/rikkahub"
 "$rk" --no-daemon --no-configuration-cache --max-workers="${GRADLE_WORKERS:-2}" \
   -Dorg.gradle.jvmargs="-Xmx${RIKKA_HEAP:-4g} -Dfile.encoding=UTF-8" \
   -Pkotlin.compiler.execution.strategy=in-process assembleGithubDebug
 if [[ ${RUN_PHONE_TESTS:-0} == 1 ]]; then
   "$rk" --no-daemon --no-configuration-cache --max-workers="${GRADLE_WORKERS:-2}" \
     -Dorg.gradle.jvmargs="-Xmx${RIKKA_HEAP:-4g}" -Pkotlin.compiler.execution.strategy=in-process \
     :app:testGithubDebugUnitTest \
     --tests '*PhoneUseToolTest' --tests '*ChatFloatingTrackerTest' --tests '*FloatingChatUiStateTest'
 fi
 "$rk" --no-daemon --no-configuration-cache --max-workers="${GRADLE_WORKERS:-2}" \
   -I "$kit/deliverables/dependency-evidence.init.gradle" \
   :app:floatingFixDependencyEvidence :app:dependencyInsight --configuration githubDebugRuntimeClasspath --dependency floatingx
) 2>&1 | tee "$kit/evidence/rikkahub-rebuild.log"
echo "Unsigned APKs: $kit/sources/rikkahub/app/build/outputs/apk/github/debug/"
echo 'Run verify-apk.sh --unsigned on the arm64-v8a APK, then sign it in the protected environment.'
