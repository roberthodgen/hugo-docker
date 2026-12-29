# AGENTS.md

## Overview
Docker images for Hugo static site generator. Small Alpine-based images, ~26MB base / ~30MB extended.
Images published as `roberthodgen/hugo:<tag>`.

## Structure
- `0.53/` – Hugo 0.53, Dockerfile + Makefile
- `0.53-extended/` – Hugo 0.53 extended, Dockerfile + Makefile
- `0.67.0/` – Hugo 0.67.0, Dockerfile + Makefile
- `0.67.0-extended/` – Hugo 0.67.0 extended, Dockerfile + Makefile

Each version dir builds independently. No monorepo build system, no tests, no CI config in repo.

## Build
From a version directory:
```sh
cd 0.67.0
make build
```
Runs:
`docker build --rm=false -t roberthodgen/hugo:${VERSION} --pull --build-arg VERSION=${VERSION} .`

Docker must be in PATH. `VERSION` is set in Makefile.

## Run
Container workdir is `/usr/src/hugo` and ENTRYPOINT is `hugo`.

Dev server:
```sh
docker run -p 1313:1313 -v $(pwd):/usr/src/hugo roberthodgen/hugo serve --bind=0.0.0.0
```
Hugo defaults to localhost; `--bind=0.0.0.0` is required.

Build site for CI/CD:
```sh
docker run --rm -v $(pwd):/usr/src/hugo roberthodgen/hugo
```

## Dockerfile notes
Multi-stage:
- Setup stage `buildpack-deps:bionic-curl` downloads checksums + tarball from GitHub releases, verifies sha256, extracts to `/usr/bin`.
- Final stage Alpine, copies `/usr/bin/hugo`.
Extended variants use `hugo_extended_${VERSION}_Linux-64bit.tar.gz` and `apk add --no-cache libc6-compat libstdc++`.

## Conventions
- No test suite, no lint/formatter config.
- README.md is source of truth for usage examples.
- License MIT 2019 Robert Hodgen.
