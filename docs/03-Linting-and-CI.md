# Linting and CI

How this repository checks itself and keeps its pins current. The rules the linter
enforces are in [01-VQL-Standards.md](01-VQL-Standards.md) (§11 covers each check); the
make targets are listed in the [README](../README.md). This document covers the CI, the
pins and the dependency universe behind them.

## One pinned release

The linter is a Go program under `linter/`. The verifier, the smoke, and the definitions
index the linter resolves against all run through one pinned Velociraptor release, so
artefacts are checked with the exact engine that will load them. `scripts/velociraptor.sh`
downloads that release into `.cache/` (git-ignored) on first use; CI caches the same
directory, keyed on the pin file. The Go toolchain comes from the runner (`GOTOOLCHAIN=auto`
fetches the pinned version if needed).

## Continuous integration

- `.github/workflows/ci.yml` runs on every pull request and push to `main`. The jobs `lint`,
  `docs` and `go` are [BalrogsGate's](https://github.com/Get-Sybers/BalrogsGate), as in every
  repository: the hooks, secrets in the whole history, the share of comments, Markdown, links
  and spelling, then the Go module under `linter/`. `verify` runs `make lint-bin`, `make lint`,
  `make lint-test`, `make verify` and `make smoke`. A change that neither `go` nor `verify`
  depends on leaves both out. `all_green` is the one status check branch protection needs.
- `.pre-commit-config.yaml` holds the hooks that every repository runs, and the linter and the
  verifier for staged artefacts (`prek install`). Its rev pins are the single source of linter
  versions; the configuration of the tools is under `.github/`.
- `.claude/hooks/session-start.sh` gives Claude Code cloud sessions the submodules, Python
  tooling and pinned binary, so `make conform` works from the first turn.

Branches are `<type>/<description>`, pull requests squash-merge, and the PR title is a
Conventional Commit (`feat:`, `fix:`, `docs:`, `chore:`).

## The artefact trees

The linter and smoke run over two trees, `Dev/` and `Prod/`, each split into `Client/`,
`Server/` and `Notebooks/`. They ship empty: drop artefacts in and the gate covers them
with no further wiring — the smoke derives its artefact set from the trees, so it needs no
per-artefact configuration. `Dev/` holds everything waiting to be proven; `Prod/` everything
proven in a collection, where linter warnings become errors and nothing may depend on a
`Dev/`-only artefact. See [01-VQL-Standards.md](01-VQL-Standards.md) §10.

## Pins, each with one home

| Pin | Home | Raised by |
| --- | --- | --- |
| upstream submodules | `.gitmodules` | `update-pins.yml` (weekly), `make upgrade` |
| Velociraptor release | `.github/requirements/velociraptor.txt`, the checksum of each archive in `velociraptor.sha256` | `update-pins.yml`, `make upgrade` |
| Python tooling | `.github/requirements/python.in`, compiled into `python.txt` with every checksum | Dependabot (uv) |
| GitHub Actions | the workflow files (SHA-pinned, `# vX.Y.Z` comment) | Dependabot (github-actions) |
| pre-commit hooks | `.pre-commit-config.yaml` | Dependabot (pre-commit) |
| BalrogsGate | the `uses:` lines of `ci.yml` (release tag) | Dependabot (github-actions) |
| Go modules | `linter/go.mod` | Dependabot (gomod) |

`update-pins.yml` runs `make upgrade` weekly — raising the submodules to the tip of their
branch and the Velociraptor binary to its newest release — and pushes a `chore-update-pins`
branch for a manual pull request.

## The dependency universe

The linter resolves `Artifact.X()` calls and checks name collisions against a definitions
index — `scripts/universe.vql` dumps it from the pinned release — built from the upstream
definitions kept as shallow submodules under `upstream/`:

- `velociraptor` — the pinned source: the VQL reference the improper-method rules check
  against, and the sample files the smoke hosts are built from.
- `velociraptor-docs` — the Artifact Exchange.
- `DetectRaptor` — the DetectRaptor artefacts.

A call to anything outside that universe and the repo's own trees is a lint error, because
the collection would fail at launch.
