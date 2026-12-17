#!/usr/bin/env bash
set -euo pipefail

mode=${1:-}
case "$mode" in
  fmt)
    md_flags=()
    sh_flags=(-w)
    ;;
  chk)
    md_flags=(--check)
    sh_flags=(-d)
    ;;
  *)
    printf 'Usage: %s {fmt|chk}\n' "${0##*/}" >&2
    exit 2
    ;;
esac

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd -- "$root"

md_options=(--wrap 88)
sh_options=(-ln bash -i 2 -ci)

collect_files() {
  local -a patterns=()
  local pattern
  for pattern in "$@"; do
    if ((${#patterns[@]} > 0)); then
      patterns+=(-o)
    fi
    patterns+=(-name "$pattern")
  done

  find . \
    \( -name .git -o -name .devenv -o -name .direnv -o -name .sqlx -o -name target \) -prune \
    -o -type f \( "${patterns[@]}" \) -print0
}

mapfile -d '' -t md_files < <(collect_files '*.md' '*.markdown')
mapfile -d '' -t sh_files < <(collect_files '*.sh' '*.bash' '.envrc')

if ((${#md_files[@]} > 0)); then
  mdformat "${md_options[@]}" "${md_flags[@]}" "${md_files[@]}"
fi

if ((${#sh_files[@]} > 0)); then
  shfmt "${sh_options[@]}" "${sh_flags[@]}" "${sh_files[@]}"
fi

if [[ $mode == fmt ]]; then
  cargo fmt --all
  exit 0
fi

if ((${#sh_files[@]} > 0)); then
  shellcheck -s bash "${sh_files[@]}"
fi

cargo fmt --all --check
cargo clippy --workspace --all-targets --all-features -- -D warnings
