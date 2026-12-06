#!/usr/bin/env bash
# ABOUTME: Adds the shared CI caller and Dependabot config to each named repository on a feature/shared-ci branch.
# ABOUTME: Without --publish it only commits in a local clone; with --publish it pushes the branch and opens a PR.
set -euo pipefail

usage() {
  echo "usage: $(basename "$0") [--publish] <ci-workflows-commit-sha> <version-tag> <owner/repo>..." >&2
  exit 2
}

publish=false
if [ "${1:-}" = "--publish" ]; then
  publish=true
  shift
fi
[ "$#" -ge 3 ] || usage

sha="$1"
version="$2"
shift 2
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
workdir="${ROLLOUT_WORKDIR:-$(mktemp -d)}"
branch="feature/shared-ci"
title="Add shared CI workflow"
echo "clones are in $workdir"

body="$workdir/pr-body.md"
cat > "$body" <<MD
Adds one workflow that calls the shared CI in cuerv0x/ci-workflows, pinned to $version ($sha).

- Language checks for whichever of Node, Python and Rust the repository contains
- Gitleaks and Trivy scans
- Pull request size guard
- A Dependabot config, when the repository had none, so the pin and dependencies get update PRs
MD

for repo in "$@"; do
  clone="$workdir/${repo//\//__}"
  if [ ! -d "$clone" ]; then
    gh repo clone "$repo" "$clone" -- --quiet
  fi
  git -C "$clone" checkout --quiet -B "$branch"
  if ! "$root/scripts/render-caller.sh" "$clone" "$sha" "$version"; then
    echo "SKIPPED $repo: caller could not be rendered"
    continue
  fi
  git -C "$clone" add .github/workflows/ci.yml .github/dependabot.yml
  if git -C "$clone" diff --cached --quiet; then
    echo "UNCHANGED $repo"
    continue
  fi
  git -C "$clone" commit --quiet -m "Add shared CI workflow from ci-workflows $version"
  if [ "$publish" = true ]; then
    git -C "$clone" push --quiet --set-upstream origin "$branch"
    (cd "$clone" && gh pr create --title "$title" --body-file "$body" --head "$branch")
  else
    echo "PREPARED $repo (not pushed): $clone"
    git -C "$clone" show --stat --format= HEAD
  fi
done
