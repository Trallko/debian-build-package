IMAGE ?= debians-build:bookworm
SCRIPT ?= python3 debians-build

.PHONY: image example example-arm64 clean

image:
	docker build -t $(IMAGE) .

example:
	$(SCRIPT) git https://github.com/bookwar/python-gpiodev \
		--ref master \
		--config recipes/python-gpiodev.toml \
		--force \
		--docker \
		--image $(IMAGE) \
		--output dist

example-arm64:
	rm -rf sources/debians-hello dist-arm64
	mkdir -p sources
	cp -a tests/fixtures/hello-c sources/debians-hello
	$(SCRIPT) init sources/debians-hello \
		--name debians-hello \
		--version 0.1 \
		--maintainer "Debians Build <builder@example.invalid>" \
		--description "Minimal C package for arm64 build testing" \
		--profile cmake \
		--architecture any \
		--host-arch arm64 \
		--force
	$(SCRIPT) docker sources/debians-hello \
		--host-arch arm64 \
		--image $(IMAGE) \
		--output dist-arm64

clean:
	rm -rf dist dist-arm64 sources __pycache__
