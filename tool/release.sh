#!/usr/bin/env bash
# Synced from flutter-guidelines (templates/ci/release.sh) by guidelines/tool/sync_ci.sh. See guidelines/docs/ci.md.
# Starts the "Android Release Build" workflow on GitHub and prints the run's link.
# Usage: tool/release.sh <skip|internal|internal+closed-testing|closed-testing|open-testing|production> [completed|draft|inProgress] [user_fraction]
# Example: tool/release.sh production inProgress 0.2   (staged rollout to 20 %)
#          tool/release.sh internal+closed-testing         (one build on both test tracks)
set -euo pipefail

track="${1:?Usage: tool/release.sh <track> [status] [user_fraction]}"
status="${2:-completed}"
fraction="${3:-}"
case "$track" in
  skip | internal | internal+closed-testing | closed-testing | open-testing | production) ;;
  *) echo "Unknown track '$track'." >&2; exit 1 ;;
esac
case "$status" in
  completed | draft | inProgress) ;;
  *) echo "Unknown status '$status'." >&2; exit 1 ;;
esac

# The release is built from what is on GitHub, so local and remote must be the same commit.
branch="$(git rev-parse --abbrev-ref HEAD)"
case "$track" in
  internal+closed-testing | closed-testing | open-testing | production)
    if [ "$branch" != "develop" ] && [ "$branch" != "main" ]; then
      echo "'$track' is published only from develop or main, you are on '$branch'." >&2; exit 1
    fi ;;
esac
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "There are uncommitted changes. Commit them first." >&2; exit 1
fi
git fetch -q origin "$branch"
if [ "$(git rev-parse HEAD)" != "$(git rev-parse "origin/$branch")" ]; then
  echo "Local '$branch' differs from GitHub. Push or pull first." >&2; exit 1
fi

args=(-f "ref=$branch" -f "inputs[track]=$track" -f "inputs[release_status]=$status" -f "inputs[run_checks]=true")
[ -n "$fraction" ] && args+=(-f "inputs[user_fraction]=$fraction")
# return_run_details makes GitHub answer with the new run, so nothing has to guess which run is ours.
gh api -X POST "repos/{owner}/{repo}/actions/workflows/android-release.yml/dispatches" \
  "${args[@]}" -F return_run_details=true \
  --jq '"Started run \(.workflow_run_id): \(.html_url)"'
