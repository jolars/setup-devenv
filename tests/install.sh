#!/usr/bin/env bash
set -euo pipefail

installer=$PWD/install.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
export GITHUB_PATH="$tmp/path"
export DEVENV_INPUT=nixpkgs

# Stub only the build. Exercise the real jq and yq queries and PATH handoff.
nix() {
	[[ $* == "build --no-link --print-out-paths $expected#devenv" ]] || return 1
	echo "$PWD/result"
}
export -f nix
mkdir -p result/bin
cat >result/bin/devenv <<'CLI'
#!/bin/sh
test "$1" = version
CLI
chmod +x result/bin/devenv

check_install() {
	export expected=$1
	: >"$GITHUB_PATH"
	bash "$installer"
	test "$(cat "$GITHUB_PATH")" = "$PWD/result/bin"
}

cat >devenv.yaml <<'YAML'
inputs:
  nixpkgs:
    url: github:cachix/devenv-nixpkgs/rolling
YAML
check_install github:cachix/devenv-nixpkgs/rolling

cat >devenv.lock <<'JSON'
{
  "root": "root",
  "nodes": {
    "root": {"inputs": {"nixpkgs": "nixpkgs_2", "devenv": "devenv"}},
    "nixpkgs_2": {"locked": {"type": "github", "owner": "NixOS", "repo": "nixpkgs", "rev": "abc"}},
    "devenv": {"locked": {"type": "github", "owner": "cachix", "repo": "devenv", "rev": "def", "dir": "src/modules"}}
  }
}
JSON
check_install github:NixOS/nixpkgs/abc
DEVENV_INPUT=devenv check_install github:cachix/devenv/def

echo '{}' >devenv.lock
if bash "$installer"; then
	echo 'Invalid lockfile fell back to the moving branch' >&2
	exit 1
fi
