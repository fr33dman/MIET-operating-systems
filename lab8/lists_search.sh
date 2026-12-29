#!/usr/bin/env bash
if [[ $# != 1 || ! $1 =~ ^[0-9]{4}$ ]]; then
    echo "Использование: $0 ГОД" >&2
    exit 2
fi

dir=${TOP_LISTS_DIR:-$HOME/Lab_2/top_lists}
for file in books.txt films.txt music.txt; do
    case "$file" in
        books.txt) type=книга ;;
        films.txt) type=фильм ;;
        music.txt) type=музыка ;;
    esac
    [[ -f "$dir/$file" ]] || continue
    while IFS=, read -r title author year || [[ -n $year ]]; do
        if [[ $year == "$1" ]]; then
            echo "[$type] $title ($year)"
        fi
    done < "$dir/$file"
done
