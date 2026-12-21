#!/usr/bin/env bash
set -Eeuo pipefail
TITLE=${1:?title required}
LOG=${2:?log required}
REPO=${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}
body=$(cat "$LOG")
number=$(gh issue list --repo "$REPO" --state open --search "in:title $TITLE" --json number --jq '.[0].number // empty')
if [[ -n "$number" ]]; then
  gh issue edit "$number" --repo "$REPO" --title "$TITLE" --body "$body" >/dev/null
else
  gh issue create --repo "$REPO" --title "$TITLE" --body "$body" >/dev/null
fi
