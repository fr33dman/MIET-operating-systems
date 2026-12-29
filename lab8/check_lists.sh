#!/usr/bin/env bash
dir=${TOP_LISTS_DIR:-$HOME/Lab_2/top_lists}
if [[ ! -d $dir ]]; then
    echo "Каталог отсутствует: $dir"
fi
for file in books.txt films.txt music.txt; do
    if [[ -f "$dir/$file" ]]; then
        echo "$file найден"
    else
        echo "$file отсутствует"
    fi
done
