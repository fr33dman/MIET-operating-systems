#!/usr/bin/env bash
set -euo pipefail
dir=${TOP_LISTS_DIR:-$HOME/Lab_2/top_lists}
[[ -d "$dir" ]] || { echo 'Каталог отсутствует' >&2; exit 1; }
while read -r -p 'Создать резервную копию? [y/n] ' answer; do
  if [[ $answer == y || $answer == Y ]]; then
    archive="backup_top_lists_$(date +%Y%m%d_%H%M%S).tar.gz"
    [[ ! -e "$archive" ]] || { echo 'Архив уже существует' >&2; exit 1; }
    tar -czf "$archive" -C "$(dirname "$dir")" "$(basename "$dir")"
    printf 'Создан %s\n' "$archive"
    exit 0
  elif [[ $answer == n || $answer == N ]]; then
    echo 'Отмена'; exit 0
  fi
done
