#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
unset GIT_PREFIX GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
owner=ZhenyuC-Dev
plugin=../bujo-equals
repo=$owner/bujo-equals
files=(main.js manifest.json styles.css)
case "${1:-}" in ''|--check) ;; *) echo 'Usage: git publish [--check]' >&2; exit 2;; esac
check_repo() {
  test -e "$1/.git"
  test "$(git -C "$1" remote get-url origin)" = "git@github.com:$owner/$2.git" || { echo "Unexpected origin in $1" >&2; exit 1; }
  test -z "$(git -C "$1" status --porcelain)" || { echo "Commit pending changes in $1 first" >&2; exit 1; }
}
check_repo . setup
check_repo obsidian obsidian
check_repo "$plugin" bujo-equals
version=$(node -p "require('../bujo-equals/manifest.json').version")
git -C "$plugin" merge-base --is-ancestor "refs/tags/$version" HEAD
test "$(git rev-parse HEAD:obsidian)" = "$(git -C obsidian rev-parse HEAD)"
for f in "${files[@]}"; do
  git -C "$plugin" show "refs/tags/$version:$f" | cmp - "$plugin/$f"
  cmp "$plugin/$f" "obsidian/.obsidian/plugins/bujo-equals/$f"
done
echo "Verified Bujo Equals $version and pinned Obsidian files"
if [ "${1:-}" = --check ]; then exit 0; fi
ensure_private() {
  if ! gh repo view "$1" --json visibility >/dev/null 2>&1; then
    gh repo create "$1" --private
  fi
  test "$(gh repo view "$1" --json visibility --jq .visibility)" = PRIVATE
}
status=0
git -C obsidian push internal HEAD:refs/heads/master || status=1
test "$(gh api user --jq .login)" = "$owner"
ensure_private "$repo"
git -C "$plugin" push origin HEAD:refs/heads/main "refs/tags/$version"
(
  cd "$plugin"
  if ! gh release view "$version" -R "$repo" >/dev/null 2>&1; then
    gh release create "$version" "${files[@]}" -R "$repo" --verify-tag --title "Bujo Equals $version" --notes 'Download main.js, manifest.json and styles.css into .obsidian/plugins/bujo-equals/ in your vault. Restart Obsidian and enable Bujo Equals under Community plugins.'
  fi
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  gh release download "$version" -R "$repo" -D "$tmp"
  for f in "${files[@]}"; do cmp "$f" "$tmp/$f"; done
)
ensure_private "$owner/obsidian"
ensure_private "$owner/setup"
git -C obsidian push origin HEAD:refs/heads/master
git push origin HEAD:refs/heads/main
exit "$status"
