#!/usr/bin/env bash
# Report which tools listed in tools.yaml are installed, with install hints for
# the ones that are not. Exits non-zero if any tool is missing.
# Environment: TOOLS_FILE (default: scripts/tools.yaml).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOOLS_FILE="${TOOLS_FILE:-$ROOT/scripts/tools.yaml}"

command -v yq >/dev/null || {
  echo "error: yq is needed to read tools.yaml; macOS: brew install yq, other: https://github.com/mikefarah/yq" >&2
  exit 1
}
[[ -f $TOOLS_FILE ]] || {
  echo "error: tools.yaml not found at $TOOLS_FILE" >&2
  exit 1
}

missing=0
while read -r name; do
  cmd="$(NAME="$name" yq -r '.tools[strenv(NAME)].command' "$TOOLS_FILE")"
  purpose="$(NAME="$name" yq -r '.tools[strenv(NAME)].purpose' "$TOOLS_FILE")"
  check="$(NAME="$name" yq -r '.tools[strenv(NAME)].check // "true"' "$TOOLS_FILE")"
  if command -v "$cmd" >/dev/null && bash -c "$check" >/dev/null 2>&1; then
    printf 'ok       %-12s %s\n' "$name" "$purpose"
  else
    missing=1
    printf 'missing  %-12s %s\n' "$name" "$purpose"
    NAME="$name" yq -r '.tools[strenv(NAME)].install | to_entries | .[] | "           " + .key + ": " + .value' "$TOOLS_FILE"
  fi
done < <(yq -r '.tools | keys | .[]' "$TOOLS_FILE")

exit "$missing"
