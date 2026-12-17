#!/usr/bin/env bash
# Weekly official-sources sync: run sync on a detached worktree of origin/main, then open a PR
# only when data/features.json changed.
set -euo pipefail

cd "$(dirname "$0")/.."
repo="$PWD"

git fetch origin main
worktree="$(mktemp -d)"
cleanup() {
  git -C "$repo" worktree remove --force "$worktree" 2>/dev/null || rm -rf "$worktree"
  # The branch lives on the remote once pushed; the local copy would linger after the merge.
  [ -z "${branch:-}" ] || git -C "$repo" branch -D "$branch" 2>/dev/null || true
}
trap cleanup EXIT

git worktree add --detach "$worktree" origin/main
cd "$worktree"
vp install --frozen-lockfile
vp run sync

# data/sources.json changes on nearly every run (package versions, MDN commit): only a change
# to the feature data is worth a pull request.
if git diff --quiet -- data/features.json; then
  echo "Feature data unchanged."
  exit 0
fi

vp run gate
branch="sync/$(date -u +%Y-%m-%d)"
git switch -c "$branch"
git add data/
git commit -m "chore(data): sync official sources"
git push origin "$branch"
gh pr create --base main --head "$branch" \
  --title "chore(data): sync official sources $(date -u +%Y-%m-%d)" \
  --body "Weekly \`vp run sync\`. The build passed on this data. Merging deploys the site."
