#!/usr/bin/env bash
# ADR helper.
#   adr.sh new "Title"     branch, ADR file from template, index row
#   adr.sh approve NNNN    Proposed -> Accepted in the ADR file and index
# Environment: BASE (branch to start from, default main), ADR_DIR (default adrs).
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
ADR_DIR="${ADR_DIR:-$ROOT/adrs}"
TEMPLATE="$ADR_DIR/0000-template-adr.md"
INDEX="$ADR_DIR/index.md"
BASE="${BASE:-main}"

die() {
  echo "error: $*" >&2
  exit 1
}

slugify() {
  local s
  s="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-')"
  s="${s#-}"
  printf '%s' "${s%-}"
}

# Highest ADR number seen in files and in local/remote branches. Branches are
# created as adr/NNNN-*, but adrs/NNNN-* and any letter case are counted too,
# since people will get the prefix wrong.
max_number() {
  local max=0 name n ref
  for name in "$ADR_DIR"/[0-9][0-9][0-9][0-9]-*.md; do
    [[ -e $name ]] || continue
    n="${name##*/}"
    n=$((10#${n:0:4}))
    ((n > max)) && max=$n
  done
  while read -r ref; do
    ref="$(printf '%s' "$ref" | tr '[:upper:]' '[:lower:]')"
    if [[ $ref =~ (^|/)adrs?/([0-9]{4})- ]]; then
      n=$((10#${BASH_REMATCH[2]}))
      ((n > max)) && max=$n
    fi
  done < <(git for-each-ref --format='%(refname:short)' refs/heads refs/remotes)
  echo "$max"
}

# Write the template to stdout with heading, status and date filled in.
render_template() {
  local num="$1" title="$2" line
  while IFS= read -r line || [[ -n $line ]]; do
    case "$line" in
    "# NNNN."*) line="# $num. $title" ;;
    "- Status:"*) line="- Status: Proposed" ;;
    "- Date:"*) line="- Date: $(date +%F)" ;;
    esac
    printf '%s\n' "$line"
  done <"$TEMPLATE"
}

# Print the index with a new row after the last table line.
index_with_row() {
  local row="$1" lines=() line i=0 last=-1
  while IFS= read -r line || [[ -n $line ]]; do
    lines+=("$line")
    [[ $line == \|* ]] && last=$i
    i=$((i + 1))
  done <"$INDEX"
  ((last >= 0)) || die "no table found in $INDEX"
  for i in "${!lines[@]}"; do
    printf '%s\n' "${lines[$i]}"
    ((i == last)) && printf '%s\n' "$row"
  done
}

# Copy the template and index into a stash directory before switching branches.
stash_scaffold() {
  local dir="$1" f
  for f in "$TEMPLATE" "$INDEX"; do
    [[ -e $f ]] && cp "$f" "$dir/"
  done
  return 0
}

# After switching, create ADR_DIR and restore any scaffold file the base lacks.
restore_scaffold() {
  local dir="$1" f
  mkdir -p "$ADR_DIR"
  for f in "$TEMPLATE" "$INDEX"; do
    [[ -e $f || ! -e $dir/${f##*/} ]] || cp "$dir/${f##*/}" "$f"
  done
  return 0
}

cmd_new() {
  local title="${1:-}"
  [[ -n $title ]] || die 'usage: adr.sh new "Title"'
  local slug num branch file
  slug="$(slugify "$title")"
  [[ -n $slug ]] || die "title has no usable characters"
  git rev-parse --verify --quiet "$BASE^{commit}" >/dev/null ||
    die "base branch '$BASE' not found (set BASE=<branch>)"
  num="$(printf '%04d' $(($(max_number) + 1)))"
  branch="adr/$num-$slug"
  file="$ADR_DIR/$num-$slug.md"
  local scaffold
  scaffold="$(mktemp -d)"
  stash_scaffold "$scaffold"
  git switch -q -c "$branch" "$BASE"
  restore_scaffold "$scaffold"
  rm -rf "$scaffold"
  [[ -e $TEMPLATE && -e $INDEX ]] ||
    die "no ADR template or index on '$BASE' or the starting branch"
  render_template "$num" "$title" >"$file"
  index_with_row "| $num | [$title]($num-$slug.md) | Proposed |" >"$INDEX.tmp"
  mv "$INDEX.tmp" "$INDEX"
  echo "created $branch and ${file#"$ROOT"/}"
}

adr_status() {
  local line
  while IFS= read -r line; do
    if [[ $line == "- Status: "* ]]; then
      echo "${line#- Status: }"
      return
    fi
  done <"$1"
}

# Rewrite the first Status and Date lines of an ADR file.
set_status() {
  local file="$1" status="$2" line seen_s=0 seen_d=0
  while IFS= read -r line || [[ -n $line ]]; do
    if ((seen_s == 0)) && [[ $line == "- Status: "* ]]; then
      line="- Status: $status"
      seen_s=1
    elif ((seen_d == 0)) && [[ $line == "- Date: "* ]]; then
      line="- Date: $(date +%F)"
      seen_d=1
    fi
    printf '%s\n' "$line"
  done <"$file"
}

# Print the index with the given ADR's row status changed.
set_index_status() {
  local num="$1" status="$2" line
  while IFS= read -r line || [[ -n $line ]]; do
    if [[ $line == "| $num |"* ]]; then
      line="${line%|*|}| $status |"
    fi
    printf '%s\n' "$line"
  done <"$INDEX"
}

cmd_approve() {
  local num="${1:-}"
  [[ $num =~ ^[0-9]{4}$ ]] || die "usage: adr.sh approve NNNN"
  local matches=("$ADR_DIR/$num"-*.md)
  [[ -e ${matches[0]} ]] || die "no ADR numbered $num"
  local file="${matches[0]}" current
  current="$(adr_status "$file")"
  [[ $current == "Proposed" ]] ||
    die "$num is '$current'; only Proposed can become Accepted"
  set_status "$file" Accepted >"$file.tmp"
  mv "$file.tmp" "$file"
  set_index_status "$num" Accepted >"$INDEX.tmp"
  mv "$INDEX.tmp" "$INDEX"
  echo "accepted ${file#"$ROOT"/}"
}

main() {
  local cmd="${1:-}"
  shift || true
  case "$cmd" in
  new) cmd_new "$@" ;;
  approve) cmd_approve "$@" ;;
  *) die 'usage: adr.sh new "Title" | adr.sh approve NNNN' ;;
  esac
}

main "$@"
