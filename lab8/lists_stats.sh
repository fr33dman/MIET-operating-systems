#!/usr/bin/env bash
dir=${TOP_LISTS_DIR:-$HOME/Lab_2/top_lists}
for file in books.txt films.txt music.txt; do
    if [[ ! -f "$dir/$file" ]]; then
        echo "$file отсутствует"
        continue
    fi
    count=$(wc -l < "$dir/$file")
    if (( count == 5 )); then
        status=полный
    else
        status=неполный
    fi
    echo "$file: $count ($status)"
done
