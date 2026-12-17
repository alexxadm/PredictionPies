#!/usr/bin/env bash
set -euo pipefail

if (($# != 1)); then
  printf 'Usage: %s COMMIT_MSG_FILE\n' "${0##*/}" >&2
  exit 2
fi

if [[ ! -f $1 ]]; then
  printf 'Commit message file not found: %s\n' "$1" >&2
  exit 1
fi

convco check --from-stdin --strip <"$1"
