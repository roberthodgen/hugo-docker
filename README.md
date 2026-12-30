# hugo-docker
Docker images for Hugo static site generator.

Small images based on alpine (final size about 26MB and 30MB for extended).

## Usage

Pull the latest image, or see other (Images)[#images] below:

### Updating to latest Hugo version

The repo includes a skill and script to automatically create a new version:

```bash
# 1. Ensure Docker Hub login
docker login

# 2. Run the update script
./scripts/update-hugo-version.sh
```

The script will:
- Fetch the latest Hugo release from GitHub
- Create `VERSION/` and `VERSION-extended/` with Dockerfile and Makefile
- Build both images
- Push `roberthodgen/hugo:VERSION` and `roberthodgen/hugo:VERSION-extended`

After running, update `README.md` with the new image entries and commit with a conventional message, e.g.:

```bash
git add .
git commit -m "feat(hugo): add vX.Y.Z"
```

The skill is documented in `skills/update-hugo-version.md`.

Pull the latest image, or see other (Images)[#images] below:

```
$ docker pull roberthodgen/hugo
```

### Development server

Note: Hugo by default sets a listen address, you'll need to use `--bind=0.0.0.0`.

Example:

```
$ docker run -p=1313:1313 -v=$(pwd):/usr/src/hugo roberthodgen/hugo serve --bind=0.0.0.0
```

### Building for CI or CD

Below is an example `Makefile` to build using this image.

Following this process you can:
- Sync `./public` with a S3 bucket
- Run a static server like nginx

```
ifeq (, $(shell which docker))
	$(error "docker not in $(PATH)!")
endif

.PHONY: build
build: clean
	@docker run --rm=true -v=$(shell pwd):/usr/src/hugo roberthodgen/hugo

.PHONY: clean
clean:
	@rm -rfd public

.PHONY: serve
serve:
	@docker run --rm=true -p=1313:1313 -v=$(shell pwd):/usr/src/hugo roberthodgen/hugo serve --bind=0.0.0.0
```

## Images

### `roberthodgen/hugo:0.67.0`, `roberthodgen/hugo:latest`

Hugo 0.67.0 https://github.com/gohugoio/hugo/releases/tag/v0.67.0

### `roberthodgen/hugo:0.67.0-extended`

Hugo 0.67.0 Extended https://github.com/gohugoio/hugo/releases/tag/v0.67.0

### `roberthodgen/hugo:0.53`

Hugo 0.53 https://github.com/gohugoio/hugo/releases/tag/v0.53

### `roberthodgen/hugo:0.53-extended`

Hugo 0.53 Extended https://github.com/gohugoio/hugo/releases/tag/v0.53

### `roberthodgen/hugo:0.173.2`, `roberthodgen/hugo:latest`

Hugo 0.173.2 https://github.com/gohugoio/hugo/releases/tag/v0.173.2

### `roberthodgen/hugo:0.173.2-extended`

Hugo 0.173.2 Extended https://github.com/gohugoio/hugo/releases/tag/v0.173.2
