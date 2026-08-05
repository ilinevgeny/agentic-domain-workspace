# Agentic Domain Workspace CLI

SHELL := /bin/bash
.DEFAULT_GOAL := help

AI_WORKSPACE := ./bin/ai-workspace.sh

.PHONY: bootstrap generate init-domain list-projects ls setup new-project remove-project rm sync sync-all new-task complete new-feature complete-feature new-feature-task status registry help

bootstrap:
	@./bin/bootstrap.sh

generate:
	@./bin/generate-configs.sh

init-domain:
	@$(AI_WORKSPACE) init-domain

list-projects:
	@$(AI_WORKSPACE) list-projects

ls: list-projects

setup:
	@$(AI_WORKSPACE) setup $(p)

new-project:
	@$(AI_WORKSPACE) new-project $(p)

remove-project:
	@$(AI_WORKSPACE) remove-project $(p)

rm:
	@$(AI_WORKSPACE) remove-project $(p)

sync:
	@$(AI_WORKSPACE) sync $(p)

sync-all:
	@$(AI_WORKSPACE) sync-all

new-task:
	@$(AI_WORKSPACE) new-task $(t) $(if $(o),$(o),)

complete:
	@$(AI_WORKSPACE) complete $(t)

new-feature:
	@$(AI_WORKSPACE) new-feature $(f) $(if $(o),$(o),)

complete-feature:
	@$(AI_WORKSPACE) complete-feature $(f)

new-feature-task:
	@$(AI_WORKSPACE) new-feature-task $(f) $(t)

status:
	@$(AI_WORKSPACE) status

registry:
	@cat projects/_registry.yaml

help:
	@echo "Agentic Domain Workspace"
	@echo ""
	@echo "  make bootstrap                         Initialize local configuration"
	@echo "  make init-domain                       Create domain instructions"
	@echo "  make new-project p=/path/to/project    Register a project"
	@echo "  make setup p=<project>                 Connect a registered project"
	@echo "  make ls                                List projects"
	@echo "  make status                            Show workspace status"
	@echo "  make new-task t=PROJECT-123            Create a task"
	@echo "  make new-feature f=feature-name        Create a feature"
