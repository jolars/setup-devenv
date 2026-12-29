#!/usr/bin/env bash
set -euo pipefail

if [[ -f devenv.lock ]]; then
	# Follow the root input even when another node has the same name.
	source_ref=$(jq -er --arg input "$DEVENV_INPUT" '
        .nodes as $nodes
        | $nodes[$nodes[.root].inputs[$input]].locked
        | if .type == "github" and .owner and .repo and .rev then
            "github:\(.owner)/\(.repo)/\(.rev)"
          else
            error("Expected a locked GitHub input named \($input) in devenv.lock")
          end
    ' devenv.lock)
elif [[ -f devenv.yaml && $DEVENV_INPUT == nixpkgs ]]; then
	source_ref=$(yq -er '.inputs.nixpkgs.url' devenv.yaml)
else
	echo "Expected devenv.lock with input '$DEVENV_INPUT' in $PWD" >&2
	exit 1
fi

echo "Installing devenv from $source_ref"
out=$(nix build --no-link --print-out-paths "$source_ref#devenv")
"$out/bin/devenv" version
echo "$out/bin" >>"$GITHUB_PATH"
