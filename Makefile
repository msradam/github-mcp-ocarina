# Needs GITHUB_PERSONAL_ACCESS_TOKEN in the environment (a read-only token).
# Override the binary with `make test OCARINA=./ocarina`.
OCARINA ?= ocarina

.PHONY: test smoke governance audit validate
test: smoke governance audit

smoke: ; $(OCARINA) play rondos/smoke.yaml
governance: ; $(OCARINA) play rondos/governance.yaml
audit: ; $(OCARINA) play rondos/repo-audit.yaml

validate: ; @for f in rondos/*.yaml; do $(OCARINA) validate $$f; done
