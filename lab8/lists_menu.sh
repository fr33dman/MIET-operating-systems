#!/usr/bin/env bash
dir=${TOP_LISTS_DIR:-$HOME/Lab_2/top_lists}
printf '1. Книги\n2. Фильмы\n3. Музыка\n0. Выход\n'
while read -r -p 'Выбор: ' choice; do
    case "$choice" in
        1) file=books.txt ;;
        2) file=films.txt ;;
        3) file=music.txt ;;
        0) exit 0 ;;
        *) echo 'Неверный выбор'; continue ;;
    esac
    sort -t, -k3,3n "$dir/$file"
done
