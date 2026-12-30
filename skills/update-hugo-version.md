---
name: update-hugo-version
description: Automate Hugo version bump, Docker build/publish, README update and commit
---

# Update Hugo Version

## When to use
Run this skill when the hugo-docker repo needs to be updated to the latest Hugo release.

## Prerequisites
- Docker installed and `docker login` completed for `roberthodgen`
- `jq` installed for JSON parsing
- Git working tree clean
- Bash 4+

## Steps
1. Run the update script to detect latest version, create directories, build and push images:
   ```bash
   ./scripts/update-hugo-version.sh
   ```
   The script:
   - Fetches latest tag from `https://api.github.com/repos/gohugoio/hugo/releases/latest`
   - Creates `VERSION/` and `VERSION-extended/` with Dockerfile and Makefile templates
   - Builds both images via `make build`
   - Pushes `roberthodgen/hugo:VERSION` and `roberthodgen/hugo:VERSION-extended`
   - Outputs the VERSION for README update

2. Update `README.md`:
   - Add entries under `## Images` following existing format:
     ```
     ### `roberthodgen/hugo:VERSION`
     Hugo VERSION https://github.com/gohugoio/hugo/releases/tag/vVERSION
     
     ### `roberthodgen/hugo:VERSION-extended`
     Hugo VERSION Extended https://github.com/gohugoio/hugo/releases/tag/vVERSION
     ```

3. Commit changes:
   ```bash
   git add .
   git commit -m "feat(hugo): add vVERSION"
   ```
   Push if desired.

## Notes
- The script aborts if version directory already exists.
- Ensure Docker Hub credentials are valid before running script.
- The skill follows the existing repo pattern used for 0.53, 0.67.0, and 0.173.2.
