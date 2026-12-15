#!/usr/bin/env bash
set -euo pipefail

pull_request="repos/$GITHUB_REPOSITORY/pulls/$PR_NUMBER"
smoke_workflow="repos/$GITHUB_REPOSITORY/actions/workflows/formula-smoke-tests.yaml/runs"

if ! gh api "$pull_request" | jq -e \
  --arg repo "$GITHUB_REPOSITORY" --arg bot "$APP_LOGIN" --arg sha "$PR_HEAD_SHA" \
  '.state == "open" and (.draft | not) and .user.login == $bot and
   .base.ref == "main" and .head.repo.full_name == $repo and
   .head.ref == "auto-bump" and .head.sha == $sha' >/dev/null; then
  echo "::error::PR #$PR_NUMBER is not the expected formula bump at $PR_HEAD_SHA."
  exit 1
fi
echo "verified=true" >> "$GITHUB_OUTPUT"

wait_for_smoke_tests() {
  local attempt run
  for ((attempt = 1; attempt <= 45; attempt++)); do
    run=$(GH_TOKEN="$ACTIONS_READ_TOKEN" gh api --method GET "$smoke_workflow" \
      -f event=pull_request -f branch=auto-bump -f head_sha="$PR_HEAD_SHA" \
      | jq -c --arg repo "$GITHUB_REPOSITORY" --arg bot "$APP_LOGIN" \
        '[.workflow_runs[] | select(.head_repository.full_name == $repo and .actor.login == $bot)][0]')
    if [[ $(jq -r '.status' <<< "$run") == completed ]]; then
      local conclusion url
      conclusion=$(jq -r '.conclusion' <<< "$run")
      url=$(jq -r '.html_url' <<< "$run")
      if [[ "$conclusion" != success ]]; then
        echo "::error::Formula smoke tests finished with $conclusion. $url"
        return 1
      fi
      echo "Formula smoke tests passed. $url"
      return 0
    fi
    sleep 20
  done
  echo "::error::Formula smoke tests did not complete within 15 minutes for $PR_HEAD_SHA."
  return 1
}

wait_for_smoke_tests

merged=$(gh api --method PUT "$pull_request/merge" \
  -f sha="$PR_HEAD_SHA" -f merge_method=squash \
  -f "commit_title=🧹 chore: bump formula versions (#$PR_NUMBER)" --jq '.merged')
if [[ "$merged" != true ]]; then
  echo "::error::GitHub did not merge PR #$PR_NUMBER."
  exit 1
fi
