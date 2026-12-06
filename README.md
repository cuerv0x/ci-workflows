# ci-workflows

Reusable GitHub Actions workflows shared across projects. A project adds one small caller file and gets
language checks, security scans and a pull request size guard, all maintained here.

## What a project gets

`ci.yml` is the entry point. It looks at the project and runs what applies:

| Found in the project | Workflow | Checks |
|---|---|---|
| `package.json` | `node.yml` | install, then the `lint`, `typecheck`, `test` and `build` scripts that exist |
| `pyproject.toml` or `requirements.txt` | `python.yml` | install with uv, byte-compile, Ruff when configured, pytest when test files exist |
| `Cargo.toml` | `rust.yml` | `cargo fmt --check`, `cargo clippy` (warnings reported, not fatal), `cargo test` |
| always | `security.yml` | Gitleaks over the history, Trivy filesystem scan |
| pull requests | `pr-size-guard.yml` | fails above 40 changed files |

Steps with nothing to run are skipped with a notice, so a project without tests or lint configuration passes.

## Adding it to a project

From a checkout of this repository, with the commit SHA and tag of the release to pin:

```sh
scripts/rollout.sh <sha> <tag> <owner/repo>...            # commit in a local clone only
scripts/rollout.sh --publish <sha> <tag> <owner/repo>...  # also push the branch and open a PR
```

This writes `.github/workflows/ci.yml` from `templates/ci.yml` and, when the project has none, a
`.github/dependabot.yml` covering the ecosystems it found. Dependabot then opens a PR in each project
when a new release is tagged here.

`scripts/render-caller.sh <project-dir> <sha> <tag>` does only the file writing, for a project already
checked out.

## Options

The caller can pass inputs to `ci.yml`:

| Input | Default | Meaning |
|---|---|---|
| `working-directory` | `.` | where the language manifests are |
| `security` | `true` | run Gitleaks and Trivy |
| `clippy-deny-warnings` | `false` | fail Rust projects on Clippy warnings |
| `max-changed-files` | `40` | pull request size limit |

## Changing a workflow

`self-test.yml` runs the script tests and calls every reusable workflow against the projects in `fixtures/`.
Third-party actions are pinned to full commit SHAs. After merging, tag a release so Dependabot can offer it
to the projects.
