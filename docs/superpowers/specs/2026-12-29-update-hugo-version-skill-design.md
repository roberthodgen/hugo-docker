# Update Hugo Version Skill Design

## Overview
Create a reusable OpenCode skill and supporting script to automatically bring the hugo-docker repo up to date with the latest Hugo release, build and publish Docker images, document them in README.md, and commit changes with a conventional commit message.

## Purpose
- Eliminate manual repetition of version bumping, Dockerfile creation, builds, publishes, and documentation.
- Ensure consistency with existing version directories, Dockerfiles, Makefiles, and README style.
- Provide a discoverable skill that can be invoked in-repo.

## Scope
- Detect latest Hugo release tag from GitHub API.
- Create `VERSION/` and `VERSION-extended/` directories with Dockerfile and Makefile matching existing patterns.
- Build both images locally.
- Push images to Docker Hub `roberthodgen/hugo:VERSION` and `roberthodgen/hugo:VERSION-extended`.
- Update README.md with new image entries.
- Commit changes with conventional commit `feat(hugo): add vX.Y.Z`.

Out of scope: automated semantic version selection, changelog generation, or CI integration.

## Architecture
- Skill file: `skills/update-hugo-version.md` — OpenCode skill metadata and step-by-step instructions.
- Script: `scripts/update-hugo-version.sh` — implements deterministic steps 1-4 and 6.
- Agent responsibilities: README update formatting and final commit message review.

## Components
### Skill file
- Description: Automates Hugo version update workflow.
- When to use: When repo needs new Hugo version.
- Prerequisites: Docker, docker login credentials available, git clean working tree.
- Steps:
  1. Run script to fetch latest version and create dirs, build, push.
  2. Update README.md with new entries.
  3. Stage, commit with conventional message, push.

### Script
- Fetch latest tag: `curl -s https://api.github.com/repos/gohugoio/hugo/releases/latest | jq -r .tag_name`
- Strip leading `v` for VERSION.
- Create directories and template files from existing 0.67.0 pattern.
- Build with `make build` in each dir.
- Push images: `docker push roberthodgen/hugo:VERSION` and `...-extended`.
- Output version for README step.

## Data Flow
1. Agent invokes skill.
2. Skill instructs to run script.
3. Script creates dirs, builds, pushes, outputs VERSION.
4. Agent updates README.md.
5. Agent commits with conventional message.

## Error Handling
- If GitHub API fails, abort.
- If version already exists, abort with message.
- If docker build fails, abort.
- If docker push fails due to auth, abort with instruction to login.

## Testing
- Dry run script with `--dry-run` flag to output planned actions without building/pushing.
- Verify created Dockerfile matches template.
- Verify README entries match existing format.

## Constraints
- Must preserve existing Dockerfile pattern: multi-stage buildpack-deps:bionic-curl → alpine.
- Must use VERSION ARG default.
- Must keep Makefile identical to existing.
- README entries must follow existing sections.

## Open Questions
- Docker Hub credentials management: assume `docker login` done beforehand.
- Commit push: assume user wants push or just commit? Default to commit only.

## Acceptance Criteria
- Skill file exists at `skills/update-hugo-version.md`.
- Script exists at `scripts/update-hugo-version.sh` and is executable.
- Running workflow creates correct dirs for latest version.
- Images build and push successfully.
- README updated with new entries.
- Conventional commit created.
