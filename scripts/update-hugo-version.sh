#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Check dependencies
command -v jq >/dev/null 2>&1 || { echo "jq is required"; exit 1; }
command -v docker >/dev/null 2>&1 || { echo "docker is required"; exit 1; }

# Fetch latest Hugo version
VERSION_TAG=$(curl -s https://api.github.com/repos/gohugoio/hugo/releases/latest | jq -r .tag_name)
VERSION=${VERSION_TAG#v}

echo "Latest Hugo version: $VERSION"

# Guard against existing version
if [ -d "$REPO_ROOT/$VERSION" ] || [ -d "$REPO_ROOT/$VERSION-extended" ]; then
  echo "Version $VERSION already exists. Aborting."
  exit 1
fi

# Create directories
mkdir -p "$VERSION" "$VERSION-extended"

# Template Dockerfile regular
cat > "$VERSION/Dockerfile" <<EOF
FROM buildpack-deps:bionic-curl AS setup

ARG VERSION=$VERSION

WORKDIR /tmp

RUN wget https://github.com/gohugoio/hugo/releases/download/v\${VERSION}/hugo_\${VERSION}_checksums.txt

RUN wget https://github.com/gohugoio/hugo/releases/download/v\${VERSION}/hugo_\${VERSION}_Linux-64bit.tar.gz

RUN sha256sum -c hugo_\${VERSION}_checksums.txt --ignore-missing

RUN tar -xf hugo_\${VERSION}_Linux-64bit.tar.gz -C /usr/bin

FROM alpine AS final

COPY --from=setup /usr/bin/hugo /usr/bin/hugo

RUN mkdir -p /usr/src/hugo

WORKDIR /usr/src/hugo

ENTRYPOINT [ "hugo" ]
EOF

# Makefile regular
cat > "$VERSION/Makefile" <<EOF
VERSION=$VERSION

ifeq (, \$(shell which docker))
	\$(error "docker not in \$(PATH)!")
endif

.PHONY: build
build:
	@docker build --rm=false -t roberthodgen/hugo:\${VERSION} --pull --build-arg VERSION=\${VERSION} .
EOF

# Dockerfile extended
cat > "$VERSION-extended/Dockerfile" <<EOF
FROM buildpack-deps:bionic-curl AS setup

ARG VERSION=$VERSION

WORKDIR /tmp

RUN wget https://github.com/gohugoio/hugo/releases/download/v\${VERSION}/hugo_\${VERSION}_checksums.txt

RUN wget https://github.com/gohugoio/hugo/releases/download/v\${VERSION}/hugo_extended_\${VERSION}_Linux-64bit.tar.gz

RUN sha256sum -c hugo_\${VERSION}_checksums.txt --ignore-missing

RUN tar -xf hugo_extended_\${VERSION}_Linux-64bit.tar.gz -C /usr/bin

FROM alpine AS final

COPY --from=setup /usr/bin/hugo /usr/bin/hugo

RUN apk add --no-cache libc6-compat libstdc++  \\
    && mkdir -p /usr/src/hugo

WORKDIR /usr/src/hugo

ENTRYPOINT [ "hugo" ]
EOF

# Makefile extended
cat > "$VERSION-extended/Makefile" <<EOF
VERSION=$VERSION

ifeq (, \$(shell which docker))
	\$(error "docker not in \$(PATH)!")
endif

.PHONY: build
build:
	@docker build --rm=false -t roberthodgen/hugo:\${VERSION}-extended --pull --build-arg VERSION=\${VERSION} .
EOF

echo "Created directories for $VERSION"

# Build images
echo "Building regular image..."
make -C "$VERSION" build
echo "Building extended image..."
make -C "$VERSION-extended" build

# Push images
echo "Pushing images..."
docker push "roberthodgen/hugo:${VERSION}"
docker push "roberthodgen/hugo:${VERSION}-extended"

echo "Done. Version $VERSION created, built and pushed."
echo "$VERSION"
