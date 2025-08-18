# Multi-stage Agent Pipeline

## Quickstart

```
git clone https://github.com/aubronsamuel-hash/app C:\Users\SAM\app
cd C:\Users\SAM\app
pwsh -File .\scripts\agent.ps1 -Stage stage_1_bootstrap
```

## Workflow

* Each stage is described in `stages.yml`.
* `./scripts/agent.ps1 -Stage <name>` runs build, lint, tests, smoke, then pushes branch `feature/<stage>` and opens a PR labeled `ready-to-merge`.
* CI (`.github/workflows/ci.yml`) runs backend tests, frontend build and typecheck, and docker compose smoke tests.
* `automerge.yml` enables auto-merge once checks pass and label `ready-to-merge` is present.
* `stage-runner.yml` pushes the next stage branch after merge to `main`.

## Rollback

To revert the last merged stage:

```
git checkout main
git revert HEAD^ -m 1
git tag -d v0.1.0 && git push origin :refs/tags/v0.1.0
```

## Validation Checklist

- python --version
- node --version
- docker --version
- `pwsh -File .\scripts\agent.ps1 -Stage stage_1_bootstrap`
- Confirm PR opens and CI runs.
- After merge, confirm next stage PR appears.
