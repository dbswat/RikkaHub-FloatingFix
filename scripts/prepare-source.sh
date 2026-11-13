#!/usr/bin/env bash
set -euo pipefail
kit="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$kit/sources"
for spec in 'rikkahub https://github.com/rikkahub/rikkahub e033a47d395fe57d16db2144069c3abdb7117547' 'FloatingX https://github.com/Petterpx/FloatingX e4abf8cb6fd5a54cbacb1926a5cf827a68a00623'; do
 read -r name url commit <<<"$spec"
 target="$kit/sources/$name"
 [[ ! -e $target ]] || { echo "Refusing to overwrite existing source: $target" >&2; exit 1; }
 git clone "$url" "$target"
 git -C "$target" checkout --detach "$commit"
 done
git -C "$kit/sources/FloatingX" apply "$kit/patches/FloatingFix.patch"
git -C "$kit/sources/FloatingX" apply "$kit/patches/FloatingX-Build-Integration.patch"
git -C "$kit/sources/rikkahub" apply "$kit/patches/RikkaHub-Integration.patch"
git -C "$kit/sources/rikkahub" apply "$kit/patches/PhoneUse-Regression-Tests.patch"
git -C "$kit/sources/rikkahub" apply "$kit/patches/PhoneUse-Runtime-Smoke.patch"
