.PHONY: help setup verify reset solution cleanup test-app test-lab

help: ## Show the available commands
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | sed -E 's/:.*## /\t/' | expand -t 12

setup: ## Create the cluster and deploy the broken lab
	./scripts/setup.sh

verify: ## Check whether the lab is fixed
	./scripts/verify.sh

reset: ## Put the faults back
	./scripts/reset.sh broken

solution: ## Deploy the fixed version (spoiler)
	./scripts/reset.sh solution

cleanup: ## Delete the lab cluster
	./scripts/cleanup.sh

test-app: ## Maintainers: run the Go tests
	cd app && go vet ./... && go test ./...

test-lab: ## Maintainers: check every stage of the lab
	./scripts/test-lab.sh
