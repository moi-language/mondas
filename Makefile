MOIL ?= moil
MPKG ?= mpkg

.PHONY: test native integration publish
test:
	$(MOIL) run Contracts.moi

native:
	mkdir -p build
	$(MOIL) build Contracts.moi --native -o build/contracts
	./build/contracts

integration: test
	@set -eu; mkdir -p build; work=$$(mktemp -d "$$PWD/build/check.XXXXXX"); \
	trap 'rm -rf "$$work"' EXIT; \
	mkdir "$$work/registry" "$$work/app"; \
	cp sample.xlsx sample.json "$$work/app/"; \
	export MOIL_REGISTRY="$$work/registry"; \
	$(MPKG) publish Mondas WorkbookZip; \
	sed 's/^package mondas$$/package consumer/' Contracts.moi > "$$work/app/Main.moi"; \
	cd "$$work/app"; printf 'root.package=consumer\n' > moislang.properties; \
	$(MPKG) add mondas 0.1.0; $(MPKG) fetch --offline; \
	$(MOIL) run Main.moi

publish: test
	@test -n "$$MOIL_REGISTRY"
	$(MPKG) publish Mondas WorkbookZip
