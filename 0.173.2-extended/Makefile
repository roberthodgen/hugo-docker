VERSION=0.173.2

ifeq (, $(shell which docker))
	$(error "docker not in $(PATH)!")
endif

.PHONY: build
build:
	@docker build --rm=false -t roberthodgen/hugo:${VERSION}-extended --pull --build-arg VERSION=${VERSION} .
