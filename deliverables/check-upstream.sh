#!/usr/bin/env bash
set -euo pipefail
if [[ ${1:-} == --help ]]; then
 echo 'check-upstream.sh [RikkaHub ref, default 3.2.0] [FloatingX ref, default 3.0.0]'
 echo 'Read-only remote checks. Prints current tags and selected source; never auto-applies a patch.'
 exit 0
fi
rk_ref="${1:-3.2.0}"; fx_ref="${2:-3.0.0}"
kit="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
for spec in 'rikkahub/rikkahub' 'Petterpx/FloatingX'; do
 echo "== $spec: recent tags =="
 git ls-remote --tags --sort=version:refname "https://github.com/$spec.git" | tail -12
done
git clone -q --depth 1 --branch "$rk_ref" https://github.com/rikkahub/rikkahub.git "$tmp/rk"
git clone -q --depth 1 --branch "$fx_ref" https://github.com/Petterpx/FloatingX.git "$tmp/fx"
echo "RikkaHub commit: $(git -C "$tmp/rk" rev-parse HEAD)"
echo "FloatingX commit: $(git -C "$tmp/fx" rev-parse HEAD)"
rg -n 'floatingx|agp =|kotlin =' "$tmp/rk/gradle/libs.versions.toml"
file="$tmp/fx/floatingx-system/src/main/kotlin/com/petterp/floatingx/system/container/FxWindowContainer.kt"
if [[ ! -f $file ]]; then
 echo 'ARCHITECTURE_CHANGED: inspect the new overlay implementation; do not apply this patch.'; exit 2
fi
sed -n '/override fun setContentVisible/,/^    }/p' "$file"
if git -C "$tmp/fx" apply --check "$kit/deliverables/FloatingFix.patch"; then
 echo 'PATCH_CONTEXT_APPLIES: review lifecycle and dependency compatibility before applying.'
else
 echo 'PATCH_CONTEXT_CHANGED: may be fixed upstream or refactored; manual code review required.'
fi
