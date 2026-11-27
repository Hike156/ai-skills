#!/usr/bin/env bash
# Shared setup for GitHub workflow skills (github-code-review, github-issues,
# github-pr-workflow, github-repo-management): detects the auth method and
# extracts owner/repo from the git remote. Source this instead of
# re-deriving the logic inline:
#
#   source "<path-to-this-skill-set>/github-auth/scripts/gh-env.sh"
#
# Exports: AUTH (gh|git), GITHUB_TOKEN (if found), GH_USER, OWNER, REPO, OWNER_REPO.

if command -v gh &>/dev/null && gh auth status &>/dev/null; then
  AUTH="gh"
else
  AUTH="git"
  if [ -z "$GITHUB_TOKEN" ]; then
    if _agent_env="${AGENT_HOME:-$HOME/.config/agent}/.env"; [ -f "$_agent_env" ] && grep -q "^GITHUB_TOKEN=" "$_agent_env"; then
      GITHUB_TOKEN=$(grep "^GITHUB_TOKEN=" "$_agent_env" | head -1 | cut -d= -f2 | tr -d '\n\r')
    elif grep -q "github.com" ~/.git-credentials 2>/dev/null; then
      GITHUB_TOKEN=$(grep "github.com" ~/.git-credentials 2>/dev/null | head -1 | sed 's|https://[^:]*:\([^@]*\)@.*|\1|')
    fi
  fi
fi
export AUTH
export GITHUB_TOKEN

if [ "$AUTH" = "gh" ]; then
  GH_USER=$(gh api user --jq '.login')
else
  GH_USER=$(curl -s -H "Authorization: token $GITHUB_TOKEN" https://api.github.com/user | python3 -c "import sys,json; print(json.load(sys.stdin)['login'])")
fi
export GH_USER

REMOTE_URL=$(git remote get-url origin)
OWNER_REPO=$(echo "$REMOTE_URL" | sed -E 's|.*github\.com[:/]||; s|\.git$||')
OWNER=$(echo "$OWNER_REPO" | cut -d/ -f1)
REPO=$(echo "$OWNER_REPO" | cut -d/ -f2)
export OWNER_REPO OWNER REPO

echo "Using: $AUTH  (owner=$OWNER repo=$REPO)"
