cd "$work"
scripts=$root/lab8

run_1_1() {
    "$scripts/hello.sh"
    echo "Код возврата = $?"
}

run_1_2() {
    "$scripts/args_demo.sh" один 'два слова' 3
}

run_1_3() {
    "$scripts/check_lists.sh"
    mkdir partial
    cp top_lists/books.txt partial/
    TOP_LISTS_DIR=$work/partial "$scripts/check_lists.sh"
}

run_2_1() {
    "$scripts/lists_stats.sh"
}

run_2_2() {
    for year in 1967 1979 1975 1900; do
        echo "Поиск за $year год"
        "$scripts/lists_search.sh" "$year"
    done
}

run_2_3() {
    printf '1\n2\n3\n0\n' | "$scripts/lists_menu.sh"
}

run_3_1() {
    echo 'Порог по умолчанию — 80%'
    "$scripts/disk_monitor.sh"
    echo 'Проверка предупреждений при пороге 0%'
    "$scripts/disk_monitor.sh" 0
}

run_3_2() {
    printf 'n\n' | "$scripts/backup_lists.sh"
    printf '?\ny\n' | "$scripts/backup_lists.sh"
    tar -tzf backup_top_lists_*.tar.gz
    tar -dzf backup_top_lists_*.tar.gz
    cp backup_top_lists_*.tar.gz /results/
}

run_3_3() {
    umask 077
    printf 'karenina;Kd8!Qr54%s; karenina;2;oblonskie,vronskie;0:63:0x0:0x0\n' "$RANDOM" > users.csv
    printf 'levin;Fp5!Zx19%s;levin;0;;0:0:0x0:0x0\n' "$RANDOM" >> users.csv
    "$scripts/users.sh" create users.csv
    "$scripts/users.sh" create users.csv
    "$scripts/users.sh" delete users.csv
    "$scripts/users.sh" delete users.csv
    if id karenina || id levin; then return 1; fi
}
