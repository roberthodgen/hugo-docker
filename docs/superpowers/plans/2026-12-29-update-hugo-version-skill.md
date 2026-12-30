# Update Hugo Version Skill Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create an in-repo OpenCode skill and script that automates Hugo version detection, Dockerfile creation, image build/publish, README update, and conventional commit.

**Architecture:** Hybrid OpenCode skill markdown plus executable Bash script. Skill provides discoverable instructions and prerequisites; script implements deterministic GitHub API fetch, template generation, Docker build/push. Agent handles README formatting and commit.

**Tech Stack:** Bash, curl/jq, Docker CLI, git CLI, Markdown

**Spec:** docs/superpowers/specs/2026-12-29-update-hugo-version-skill-design.md

## Global Constraints
- Must preserve existing Dockerfile pattern: multi-stage buildpack-deps:bionic-curl → alpine
- Must use VERSION ARG default
- Must keep Makefile identical to existing
- README entries must follow existing format

## Review Focus
- GitHub API rate limit or network failure should abort with clear message
- Version already exists should abort to avoid overwrite
- Docker Hub authentication failure should abort with login instruction
- Missing jq dependency should be detected early
- README formatting drift should be prevented by matching existing template

---

### Task 1: Create skill documentation file

**Files:**
- Create: `skills/update-hugo-version.md`

**Interfaces:**
- Produces: Skill file consumable by OpenCode

- [ ] **Step 1: Write skill metadata header**
```markdown
---
name: update-hugo-version
description: Automate Hugo version bump, Docker build/publish, README update and commit
---
```

- [ ] **Step 2: Write prerequisites section**
Include prerequisites: Docker, docker login, git clean, jq installed.

- [ ] **Step 3: Write step-by-step instructions**
Reference `scripts/update-hugo-version.sh` for steps 1-4, then README update and commit steps.

- [ ] **Step 4: Run validation**
Check file exists and is readable.

- [ ] **Step 5: Commit**
```bash
git add skills/update-hugo-version.md
git commit -m "feat(skill): add update-hugo-version skill"
```

### Task 2: Create update script

**Files:**
- Create: `scripts/update-hugo-version.sh`

**Interfaces:**
- Produces: Script executable that outputs VERSION and creates dirs

- [ ] **Step 1: Write script shebang and set -euo pipefail**

- [ ] **Step 2: Implement GitHub API fetch**
```bash
VERSION_TAG=$(curl -s https://api.github.com/repos/gohugoio/hugo/releases/latest | jq -r .tag_name)
VERSION=${VERSION_TAG#v}
```

- [ ] **Step 3: Guard against existing version**
Check if `0.173.2`? Check directory existence; exit if exists.

- [ ] **Step 4: Create directory structure and template files**
Create `VERSION/Dockerfile`, `VERSION/Makefile`, `VERSION-extended/Dockerfile`, `VERSION-extended/Makefile` with templates substituting VERSION.

- [ ] **Step 5: Build images**
Run `make build` in both dirs.

- [ ] **Step 6: Push images**
`docker push roberthodgen/hugo:${VERSION}` and `...-extended`.

- [ ] **Step 7: Make executable and test dry-run**
`chmod +x scripts/update-hugo-version.sh`

- [ ] **Step 8: Commit script**
```bash
git add scripts/update-hugo-version.sh
git commit -m "feat(script): add update-hugo-version script"
```

### Task 3: Update README and commit

**Files:**
- Modify: `README.md`

**Interfaces:**
- Consumes: VERSION from script output

- [ ] **Step 1: Append README entries for new version**
Insert entries for `roberthodgen/hugo:VERSION` and `roberthodgen/hugo:VERSION-extended` matching existing format.

- [ ] **Step 2: Verify README formatting**
Check that entries follow existing sections.

- [ ] **Step 3: Stage and commit**
```bash
git add README.md
git commit -m "feat(hugo): add v${VERSION}"
```

