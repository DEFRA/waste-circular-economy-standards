.PHONY: help new approve test lint tools

help: # list targets, from the "# description" comments in this Makefile
	@grep -hE '^[a-z-]+:.*# ' $(MAKEFILE_LIST) | sed -E 's/^([a-z-]+):[^#]*# (.*)/make \1\t\2/'

tools: # check required tools, show install hints
	@scripts/check-tools.sh

new: # TITLE="Use mermaid for diagrams": branch + ADR from template + index row
	@scripts/adr.sh new "$(TITLE)"

approve: # ADR=0003: Proposed -> Accepted (file and index)
	@scripts/adr.sh approve "$(ADR)"

test: lint # run script tests (bats)
	bats scripts/adr.bats scripts/tools.bats

lint: # shellcheck, shfmt, rumdl and the Actions lockfile
	shellcheck scripts/*.sh scripts/*.bats
	shfmt -d -i 2 scripts/*.sh scripts/*.bats
	rumdl check .
	gh actions-lock --no-fix
