# Setup devenv

[![CI](https://github.com/jolars/setup-devenv/actions/workflows/ci.yml/badge.svg)](https://github.com/jolars/setup-devenv/actions/workflows/ci.yml)

Install Nix and the [devenv](https://devenv.sh/) CLI on a GitHub Actions runner.
The action uses the project's locked Nixpkgs revision to select the CLI and
enables the public devenv Cachix cache.

## Usage

Check out the project before running the action.

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: jolars/setup-devenv@v1
      - run: devenv test
```

Commit `devenv.lock` to keep CI on the same revision as the project. Run
`devenv update nixpkgs` and commit the resulting lockfile to advance it.

For a new project without a lockfile, the action reads `inputs.nixpkgs.url` from
`devenv.yaml`. The first run of `devenv shell` or `devenv update` creates the
lockfile.

### Projects in a subdirectory

Set the directory for both the action and the commands that use devenv.

```yaml
- uses: jolars/setup-devenv@v1
  with:
    working-directory: paper
- run: devenv shell -- task test
  working-directory: paper
```

### Choosing the CLI source

If a project needs a newer CLI than its locked Nixpkgs provides, select the
`devenv` input to install the CLI from the same commit as the devenv modules.

```yaml
- uses: jolars/setup-devenv@v1
  with:
    input: devenv
```

## Inputs

  | Input               | Default        | Description                                         |
  | ------------------- | -------------- | --------------------------------------------------- |
  | `working-directory` | `.`            | Directory containing the project files.             |
  | `input`             | `nixpkgs`      | Locked GitHub input whose flake provides `#devenv`. |
  | `github-token`      | `github.token` | Token Nix uses to fetch GitHub inputs.              |

Use a GitHub-hosted Linux or macOS runner. The action uses `jq` to read the
lockfile and Mike Farah's `yq` v4 for projects that only have `devenv.yaml`.
