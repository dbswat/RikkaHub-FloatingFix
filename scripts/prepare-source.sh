#!/usr/bin/env bash
set -euo pipefail
kit="$(cd "$(dirname "$0")/.." && pwd)"
cd "$kit"
[[ ! -e sources && ! -L sources ]] || { echo 'sources/ already exists; use a fresh checkout.' >&2; exit 1; }
stage="$(mktemp -d "$kit/.sources.XXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
for spec in \
  'rikkahub https://github.com/rikkahub/rikkahub 3.3.1 2435dbdf4690fe26d424b8d1ab778bcde9c6cd75' \
  'FloatingX https://github.com/Petterpx/FloatingX 3.0.0 e4abf8cb6fd5a54cbacb1926a5cf827a68a00623'; do
  read -r name url tag commit <<<"$spec"
  git clone --depth 1 --branch "$tag" "$url" "$stage/$name"
  [[ $(git -C "$stage/$name" rev-parse HEAD) == "$commit" ]] || {
    echo "Unexpected $name tag commit; stopped." >&2
    exit 1
  }
done
for patch in FloatingFix FloatingX-Build-Integration; do
  git -C "$stage/FloatingX" apply --check "$kit/patches/$patch.patch"
  git -C "$stage/FloatingX" apply --index "$kit/patches/$patch.patch"
done
for patch in RikkaHub-Integration PhoneUse-Regression-Tests PhoneUse-Runtime-Smoke; do
  git -C "$stage/rikkahub" apply --check "$kit/patches/$patch.patch"
  git -C "$stage/rikkahub" apply --index "$kit/patches/$patch.patch"
done
for src in FloatingX rikkahub; do
  git -C "$stage/$src" diff --cached --check
done
mv -T -n -- "$stage" "$kit/sources"
[[ ! -d $stage ]] || { echo 'sources/ appeared during preparation; no files replaced.' >&2; exit 1; }
