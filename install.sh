#!/bin/sh
# Installs pswarm (Prometheus) from this repository's latest release, or PSWARM_VERSION (e.g. v0.2.0).
#   curl -fsSL https://raw.githubusercontent.com/xisen-w/prometheus-cli-releases/main/install.sh | sh
set -eu
REPO=xisen-w/prometheus-cli-releases
say() { printf '%s\n' "$*"; }
fail() { say "pswarm install: $*" >&2; exit 1; }

command -v node >/dev/null 2>&1 || fail "Node.js 24 or newer is needed: https://nodejs.org"
major=$(node -p 'process.versions.node.split(".")[0]')
[ "$major" -ge 24 ] || fail "Node.js 24 or newer is needed; this is $(node --version)"
command -v npm >/dev/null 2>&1 || fail "npm is needed (it comes with Node.js)"
command -v docker >/dev/null 2>&1 || say "Note: Docker was not found. pswarm runs its agents in Docker: https://docs.docker.com/get-docker/"

version=${PSWARM_VERSION:-}
if [ -z "$version" ]; then
  version=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1)
  [ -n "$version" ] || fail "could not find the latest release of $REPO"
fi
url="https://github.com/$REPO/releases/download/$version/pswarm-${version#v}.tgz"
say "Installing pswarm $version"
npm install --global "$url"
say ""
say "Installed: $(command -v pswarm || echo 'pswarm (add npm'"'"'s global bin folder to PATH)')"
say "Next: pswarm login, then save a Claude Code token (claude setup-token) as ~/.config/prometheus/claude-oauth-token, then pswarm doctor."
