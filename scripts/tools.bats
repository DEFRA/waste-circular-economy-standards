#!/usr/bin/env bats
# Tests for scripts/check-tools.sh using fixture tool lists.

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/check-tools.sh"
  FIXTURE="$(mktemp)"
}

teardown() {
  rm -f "$FIXTURE"
}

@test "succeeds when every tool is present" {
  cat >"$FIXTURE" <<'EOF'
tools:
  sh:
    purpose: a shell
    command: sh
    install:
      any: n/a
EOF
  run env TOOLS_FILE="$FIXTURE" "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"ok"*"sh"* ]]
}

@test "fails and prints install hints for a missing tool" {
  cat >"$FIXTURE" <<'EOF'
tools:
  nosuchtool:
    purpose: testing
    command: nosuchtool-xyz
    install:
      fedora: sudo dnf install nosuchtool
      other: https://example.invalid/nosuchtool
EOF
  run env TOOLS_FILE="$FIXTURE" "$SCRIPT"
  [ "$status" -ne 0 ]
  [[ "$output" == *"missing"*"nosuchtool"* ]]
  [[ "$output" == *"sudo dnf install nosuchtool"* ]]
  [[ "$output" == *"https://example.invalid/nosuchtool"* ]]
}

@test "reports every tool, present or missing" {
  cat >"$FIXTURE" <<'EOF'
tools:
  sh:
    purpose: a shell
    command: sh
    install:
      any: n/a
  nosuchtool:
    purpose: testing
    command: nosuchtool-xyz
    install:
      any: install it
EOF
  run env TOOLS_FILE="$FIXTURE" "$SCRIPT"
  [ "$status" -ne 0 ]
  [[ "$output" == *"ok"*"sh"* ]]
  [[ "$output" == *"missing"*"nosuchtool"* ]]
}

@test "fails clearly when the tools file does not exist" {
  run env TOOLS_FILE=/nonexistent/tools.yaml "$SCRIPT"
  [ "$status" -ne 0 ]
  [[ "$output" == *"tools.yaml"* ]]
}

@test "reports missing when the command exists but its check fails" {
  cat >"$FIXTURE" <<'EOF2'
tools:
  ext:
    purpose: an extension
    command: sh
    check: "false"
    install:
      any: install the extension
EOF2
  run env TOOLS_FILE="$FIXTURE" "$SCRIPT"
  [ "$status" -ne 0 ]
  [[ "$output" == *"missing"*"ext"* ]]
  [[ "$output" == *"install the extension"* ]]
}

@test "reports ok when the command exists and its check passes" {
  cat >"$FIXTURE" <<'EOF2'
tools:
  ext:
    purpose: an extension
    command: sh
    check: "true"
    install:
      any: install the extension
EOF2
  run env TOOLS_FILE="$FIXTURE" "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"ok"*"ext"* ]]
}
