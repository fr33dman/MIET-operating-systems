LAB := $(notdir $(CURDIR))
STAGE ?= labs
IMAGE := miet-os:$(STAGE)
.DEFAULT_GOAL := run_all

.PHONY: build $(TASKS) run_all
build:
	@docker build --target $(STAGE) --platform linux/amd64 -q -t $(IMAGE) ..

$(TASKS) run_all: build
	@mkdir -p results
	@docker run --rm --platform linux/amd64 $(DOCKER_FLAGS) \
		-v "$(CURDIR)/results:/results" $(IMAGE) $(LAB) $(if $(filter run_all,$@),$(TASKS),$@)
