#!/usr/bin/env bash
set -euo pipefail

REPO="webcoyote/zola"
RULESET_NAME="Require PR checks"

BODY='
{
  "name": "Require PR checks",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["refs/heads/master"],
      "exclude": []
    }
  },
  "rules": [
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [
          {
            "context": "Tests (x86_64-unknown-linux-gnu, stable, ubuntu-22.04)",
            "integration_id": 15368
          },
          {
            "context": "Tests (x86_64-unknown-linux-musl, stable, ubuntu-22.04)",
            "integration_id": 15368
          },
          {
            "context": "Tests (aarch64-unknown-linux-gnu, stable, ubuntu-22.04-arm)",
            "integration_id": 15368
          },
          {
            "context": "Tests (x86_64-pc-windows-msvc, stable, windows-2022)",
            "integration_id": 15368
          },
          {
            "context": "Tests (x86_64-apple-darwin, stable, macos-15-intel)",
            "integration_id": 15368
          },
          {
            "context": "Tests (aarch64-apple-darwin, stable, macos-15)",
            "integration_id": 15368
          }
        ]
      }
    }
  ],
  "bypass_actors": []
}
'

# Check if ruleset already exists
RULESET_ID=$(gh api "repos/${REPO}/rulesets" --jq ".[] | select(.name == \"${RULESET_NAME}\") | .id" 2>/dev/null || true)

if [[ -n "$RULESET_ID" ]]; then
  echo "Updating existing ruleset (id: ${RULESET_ID})..."
  echo "$BODY" | gh api "repos/${REPO}/rulesets/${RULESET_ID}" -X PUT -H "Accept: application/vnd.github+json" --input -
else
  echo "Creating new ruleset..."
  echo "$BODY" | gh api "repos/${REPO}/rulesets" -X POST -H "Accept: application/vnd.github+json" --input -
fi

echo "Done: branch protection ruleset for ${REPO}"
