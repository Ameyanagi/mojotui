#!/usr/bin/env bash
# Invoke from an extracted artifact after Pixi installs its locked environment.
set -euo pipefail
source_root="$PWD"
fixture="$(mktemp -d "${TMPDIR:-/tmp}/mojotui-source-compile.XXXXXX")"
trap 'rm -rf -- "$fixture"' EXIT
mojo precompile --Werror --warn-on-unstable-apis -I "$source_root" "$source_root/moji" -o "${fixture}/moji.mojoc"
mojo precompile --Werror --warn-on-unstable-apis -I "$source_root" -I "$fixture" "$source_root/mojotui" -o "${fixture}/mojotui.mojoc"
cp conda.recipe/test_package.mojo "${fixture}/consumer.mojo"
# No source checkout on the import path: resolve Mojotui from the new .mojoc.
cd "$fixture"
mojo run -I "$fixture" consumer.mojo
echo "extracted source compiled and packaged consumer passed: ${source_root}"
