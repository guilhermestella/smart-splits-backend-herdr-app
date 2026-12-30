# Makefile for smart-splits-backend-herdr-app
#
# Targets:
#   make test        Run the test suite (installs mini.nvim if needed)
#   make test-deps   Install test dependencies only
#   make clean       Remove test dependencies

NVIM ?= nvim
MINI_DIR := .test-deps/mini.nvim
MINI_REPO := https://github.com/echasnovski/mini.nvim

.PHONY: test test-deps clean

test: test-deps
	$(NVIM) --headless -l spec/runner.lua

test-deps: $(MINI_DIR)

$(MINI_DIR):
	@mkdir -p .test-deps
	git clone --depth 1 --branch stable $(MINI_REPO) $(MINI_DIR)

clean:
	rm -rf .test-deps
