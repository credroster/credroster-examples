#!/usr/bin/env bash
# An example of a script that reads its credentials through credroster run, so it never sees a token for Credroster and
# never writes a value anywhere:
#
#   credroster run github-read=GH_TOKEN deploy-key -- ./deploy.sh staging
#
# credroster run sets GH_TOKEN and DEPLOY_KEY, then replaces itself with this script, so signals and the exit code pass
# straight through.
set -euo pipefail

: "${GH_TOKEN:?run this through credroster run (GH_TOKEN is not set)}"
: "${DEPLOY_KEY:?run this through credroster run (DEPLOY_KEY is not set)}"

environment=${1:-staging}
echo "Deploying to $environment as $(gh api user --jq .login)"
curl -fsS -H "Authorization: Bearer $DEPLOY_KEY" "https://deploy.example.com/api/deploy?env=$environment"
