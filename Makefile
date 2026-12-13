COMPOSE ?= docker compose
.PHONY: setup all verify release shell test-toolchain
setup:
	bash scripts/setup-source.sh
	$(COMPOSE) build dev
all:
	$(COMPOSE) run --rm dev bash scripts/build-all.sh
verify:
	$(COMPOSE) run --rm dev bash -ec 'd=output/$$(cat output/latest); python3 scripts/verify-images.py "$$d"; cd "$$d"; sha256sum -c SHA256SUMS'
release: verify
	mkdir -p release
	t=$$(cat output/latest); tar -czf release/RCBus-6309-$$t.tar.gz -C output "$$t"
shell:
	$(COMPOSE) run --rm dev bash
test-toolchain:
	$(COMPOSE) run --rm dev bash scripts/test-toolchain.sh
