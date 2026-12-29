# Repository guidance

This composite GitHub Action installs Nix, enables the devenv cache, and selects
the CLI from the checked-out project. Keep GitHub Actions wiring in `action.yml`
and input resolution in `install.sh`. A malformed lockfile must fail the job.

Run `devenv shell -- bash tests/install.sh` for installer tests. Run
`shellcheck install.sh tests/install.sh`,
`shfmt -d install.sh tests/install.sh`, `actionlint`,
`panache format --check .`, and `panache lint .` before pushing. Keep the README
examples in sync with the action inputs.

Versionary manages releases, `version.txt`, and `CHANGELOG.md`. The tag workflow
updates the floating major and minor tags for stable releases.
