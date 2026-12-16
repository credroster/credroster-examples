#!/usr/bin/env bash
# The step's command: it expects the credroster plugin to have set GITHUB_TOKEN, and shows that the token works and
# that the log hides it. Needs curl.
set -euo pipefail

: "${GITHUB_TOKEN:?the credroster plugin did not set GITHUB_TOKEN}"

echo "--- The token, as the log shows it"
# Buildkite replaces the value with [REDACTED] in the log, because the plugin added it to the agent's redactor.
echo "GITHUB_TOKEN=$GITHUB_TOKEN"

echo "--- Use it"
user=$(curl -fsS -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" https://api.github.com/user)
echo "Read as $(printf '%s' "$user" | sed -n 's/.*"login": *"\([^"]*\)".*/\1/p')"
