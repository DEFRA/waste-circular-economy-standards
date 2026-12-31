#!/usr/bin/env bats
# Tests for scripts/adr.sh, run against a throwaway git repository.

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/adr.sh"
  REPO="$(mktemp -d)"
  mkdir -p "$REPO/adrs"
  cp "$BATS_TEST_DIRNAME/../adrs/0000-template-adr.md" "$REPO/adrs/"
  cat >"$REPO/adrs/index.md" <<'EOF'
# ADR Index


| #    | Title                  | Status   |
|------|------------------------|----------|
| 0000 | [Readme](../README.md) | Proposed |
EOF
  cd "$REPO" || return 1
  git init -q -b main
  git config user.name test
  git config user.email test@example.invalid
  git config commit.gpgsign false
  git add -A
  git commit -q -m init
  TODAY="$(date +%F)"
}

teardown() {
  cd "$BATS_TEST_DIRNAME" || return 1
  rm -rf "$REPO"
}

@test "new requires a title" {
  run "$SCRIPT" new
  [ "$status" -ne 0 ]
}

@test "new creates branch adr/0001-slug from main" {
  run "$SCRIPT" new "Use Mermaid for diagrams!"
  [ "$status" -eq 0 ]
  [ "$(git branch --show-current)" = "adr/0001-use-mermaid-for-diagrams" ]
}

@test "new writes the ADR from the template" {
  "$SCRIPT" new "Use Mermaid"
  f=adrs/0001-use-mermaid.md
  [ -f "$f" ]
  [ "$(sed -n 1p "$f")" = "# 0001. Use Mermaid" ]
  [ "$(sed -n 3p "$f")" = "- Status: Proposed" ]
  [ "$(sed -n 4p "$f")" = "- Date: $TODAY" ]
  [[ "$(cat "$f")" == *"## Context"* ]]
}

@test "new appends a row to the index table" {
  "$SCRIPT" new "Use Mermaid"
  run tail -n 1 adrs/index.md
  [ "$output" = "| 0001 | [Use Mermaid](0001-use-mermaid.md) | Proposed |" ]
}

@test "new takes the next number after existing ADR files" {
  "$SCRIPT" new "First"
  git add -A && git commit -q -m first && git switch -q main
  git merge -q --ff-only adr/0001-first
  "$SCRIPT" new "Second"
  [ -f adrs/0002-second.md ]
}

@test "new skips numbers already claimed by other branches" {
  git branch adr/0001-other
  "$SCRIPT" new "Mine"
  [ -f adrs/0002-mine.md ]
}

@test "new skips numbers claimed by a mistaken adrs/ branch" {
  git branch adrs/0001-other
  "$SCRIPT" new "Mine"
  [ -f adrs/0002-mine.md ]
}

@test "new skips numbers claimed by a remote adrs/ branch" {
  git update-ref refs/remotes/origin/adrs/0004-other HEAD
  "$SCRIPT" new "Mine"
  [ -f adrs/0005-mine.md ]
}

@test "new skips numbers claimed by a differently cased ADR/ branch" {
  git branch ADRS/0003-other
  "$SCRIPT" new "Mine"
  [ -f adrs/0004-mine.md ]
}

@test "new ignores branches that only resemble adr branches" {
  git branch madr/0009-other
  git branch adrs-extra/0009-other
  "$SCRIPT" new "Mine"
  [ -f adrs/0001-mine.md ]
}

@test "new fails when the base branch is missing" {
  run env BASE=nope "$SCRIPT" new "Title"
  [ "$status" -ne 0 ]
  [ ! -e adrs/0001-title.md ]
}

@test "new works when the base branch has no adrs folder" {
  git rm -rq adrs && git commit -q -m "no adrs on main"
  git switch -q -c docs main~1
  run "$SCRIPT" new "Use Mermaid"
  [ "$status" -eq 0 ]
  [ "$(git branch --show-current)" = "adr/0001-use-mermaid" ]
  [ "$(sed -n 1p adrs/0001-use-mermaid.md)" = "# 0001. Use Mermaid" ]
  run tail -n 1 adrs/index.md
  [ "$output" = "| 0001 | [Use Mermaid](0001-use-mermaid.md) | Proposed |" ]
}

@test "approve moves Proposed to Accepted in file and index" {
  "$SCRIPT" new "Use Mermaid"
  run "$SCRIPT" approve 0001
  [ "$status" -eq 0 ]
  [ "$(sed -n 3p adrs/0001-use-mermaid.md)" = "- Status: Accepted" ]
  run tail -n 1 adrs/index.md
  [ "$output" = "| 0001 | [Use Mermaid](0001-use-mermaid.md) | Accepted |" ]
}

@test "approve refuses a Rejected ADR and changes nothing" {
  "$SCRIPT" new "Use Mermaid"
  f=adrs/0001-use-mermaid.md
  printf '%s\n' "$(sed 's/^- Status: .*/- Status: Rejected/' "$f")" >"$f"
  before="$(cat "$f")"
  run "$SCRIPT" approve 0001
  [ "$status" -ne 0 ]
  [ "$(cat "$f")" = "$before" ]
}

@test "approve refuses an already Accepted ADR" {
  "$SCRIPT" new "Use Mermaid"
  "$SCRIPT" approve 0001
  run "$SCRIPT" approve 0001
  [ "$status" -ne 0 ]
}

@test "approve fails for an unknown number" {
  run "$SCRIPT" approve 0042
  [ "$status" -ne 0 ]
}

@test "approve requires a number" {
  run "$SCRIPT" approve
  [ "$status" -ne 0 ]
}

@test "script avoids bash 4+ case-modification expansions (macOS ships bash 3.2)" {
  run jq -Rrs 'test("\\$\\{[A-Za-z0-9_]+(,,?|\\^\\^?)\\}")' "$SCRIPT"
  [ "$output" = "false" ]
}
