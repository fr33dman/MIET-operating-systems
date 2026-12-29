#!/usr/bin/env bash
set -euo pipefail
dir="$HOME/Lab_2/top_lists"
if [[ -e "$dir" ]]; then printf 'Каталог уже существует: %s\n' "$dir" >&2; exit 1; fi
mkdir -p "$dir"
cat > "$dir/books.txt" <<'EOF'
Мастер и Маргарита,Михаил Булгаков,1967
1984,Джордж Оруэлл,1949
Дюна,Фрэнк Герберт,1965
Хоббит,Джон Толкин,1937
Марсианин,Энди Вейер,2011
EOF
cat > "$dir/films.txt" <<'EOF'
Сталкер,Андрей Тарковский,1979
Матрица,Лана Вачовски,1999
Космическая одиссея,Стэнли Кубрик,1968
Интерстеллар,Кристофер Нолан,2014
Бегущий по лезвию,Ридли Скотт,1982
EOF
cat > "$dir/music.txt" <<'EOF'
Bohemian Rhapsody,Queen,1975
Enjoy the Silence,Depeche Mode,1990
Wish You Were Here,Pink Floyd,1975
Smells Like Teen Spirit,Nirvana,1991
Судно,Молчат Дома,2018
EOF
printf 'Кобзарь Григорий Владимирович\n' > "$dir/info.txt"
wc -l "$dir"/*.txt
