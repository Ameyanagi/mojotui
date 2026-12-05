#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
contract_check="${script_dir}/check-release-contract.sh"
release_workflow="${script_dir}/../.github/workflows/release.yml"
fixture_dir="$(mktemp -d "${TMPDIR:-/tmp}/mojotui-release-contract.XXXXXX")"
trap 'rm -rf -- "$fixture_dir"' EXIT

write_metadata() {
  local version="${1:-0.2.0}"
  local mojo="${2:-==1.2.0}"
  local recipe_version="${3:-$version}"
  local recipe_mojo="${4:-$mojo}"
  printf '%s\n' \
    '[workspace]' \
    "version = \"$version\"" \
    '[dependencies]' \
    "mojo = \"$mojo\"" >"${fixture_dir}/pixi.toml"
  mkdir -p "${fixture_dir}/conda.recipe" "${fixture_dir}/moji"
  printf '%s\n' \
    'context:' \
    "  version: \"$recipe_version\"" \
    'requirements:' \
    '  build:' \
    "    - mojo-compiler $recipe_mojo" \
    '  host:' \
    "    - mojo-compiler $recipe_mojo" \
    '  run:' \
    "    - mojo-compiler $recipe_mojo" >"${fixture_dir}/conda.recipe/recipe.yaml"
  printf '%s\n' 'Upstream commit: 6cdab9d08cd7390f8e5ee0b9f61d64340f90c44e' >"${fixture_dir}/moji/UPSTREAM.md"
  printf '## [%s] - 2026-12-05\n' "$version" >"${fixture_dir}/CHANGELOG.md"
}

expect_failure() {
  local description="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "release contract unexpectedly accepted $description" >&2
    exit 1
  fi
}

git -C "$fixture_dir" init --quiet
git -C "$fixture_dir" config user.name 'Mojotui release test'
git -C "$fixture_dir" config user.email 'release-test@example.invalid'
write_metadata
git -C "$fixture_dir" add .
git -C "$fixture_dir" commit --quiet -m 'release fixture'
commit="$(git -C "$fixture_dir" rev-parse HEAD)"
git -C "$fixture_dir" update-ref refs/remotes/origin/main "$commit"
git -C "$fixture_dir" tag --annotate v0.2.0 -m 'annotated release'

run_tag_check() {
  local sha="${1:-$commit}"
  (
    cd "$fixture_dir"
    GITHUB_REF='refs/tags/v0.2.0' \
      GITHUB_REF_NAME='v0.2.0' \
      GITHUB_SHA="$sha" \
      bash "$contract_check"
  )
}

(cd "$fixture_dir" && bash "$contract_check" --metadata-only) >/dev/null
run_tag_check >/dev/null
zero_sha="0000000000000000000000000000000000000000"
expect_failure 'a mismatched tag target' run_tag_check "$zero_sha"

git -C "$fixture_dir" tag --delete v0.2.0 >/dev/null
git -C "$fixture_dir" tag v0.2.0
expect_failure 'a lightweight tag' run_tag_check
git -C "$fixture_dir" tag --delete v0.2.0 >/dev/null
git -C "$fixture_dir" tag --annotate v0.2.0 -m 'annotated release'

write_metadata 0.2.0 '>=1.2'
expect_failure 'an inexact workspace compiler' bash -c "cd '$fixture_dir' && bash '$contract_check' --metadata-only"
write_metadata 0.2.0 ==1.2.0 0.2.0 ==1.0.0
expect_failure 'a compiler recipe mismatch' bash -c "cd '$fixture_dir' && bash '$contract_check' --metadata-only"
write_metadata 0.2.0 ==1.2.0 0.1.9
expect_failure 'a recipe version mismatch' bash -c "cd '$fixture_dir' && bash '$contract_check' --metadata-only"
write_metadata
perl -0pi -e 's/mojo-compiler ==1\.2\.0/mojo-compiler/' "${fixture_dir}/conda.recipe/recipe.yaml"
expect_failure 'an inexact recipe dependency' bash -c "cd '$fixture_dir' && bash '$contract_check' --metadata-only"

if ! grep -Fq 'GH_REPO: ${{ github.repository }}' "$release_workflow"; then
  echo 'release publisher must set GH_REPO before running outside a Git checkout' >&2
  exit 1
fi

echo 'release contract tests passed (source provenance, exact compiler, annotated tag, target, ancestry, and repository context)'
