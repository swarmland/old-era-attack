PYTHON ?= python3
VENV ?= .tmp/lint-env
BIN := $(VENV)/bin

.PHONY: setup lint test check verify graphics

setup:
	$(PYTHON) -m venv "$(VENV)"
	"$(BIN)/python" -m pip install -r requirements-dev.txt

lint:
	"$(BIN)/gdlint" .
	"$(BIN)/ruff" check .
	@for file in *.command; do zsh -n "$$file" || exit 1; done

test:
	$(PYTHON) run_tests.py

graphics:
	$(PYTHON) run_graphics.py

check: lint test

verify: lint
	$(PYTHON) run_tests.py --network --full
