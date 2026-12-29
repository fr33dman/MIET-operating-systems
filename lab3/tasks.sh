run_1_1() {
    which grep find
    whereis grep find
    echo 'which ищет по PATH, whereis также ищет исходники и страницы руководства.'
}

run_1_2() {
    grep ',19[0-9]\{2\}$' *.txt | tee /tmp/bre
    grep -E ',19[0-9]{2}$' *.txt | tee /tmp/ere
    diff -s /tmp/bre /tmp/ere
}

run_1_3() {
    printf '%s\n' [[:alpha:]][[:alpha:]][[:alpha:]][[:alpha:]][[:alpha:]].txt
    echo 'В словах books, films и music по пять букв.'
}

run_2_1() {
    pattern='^[^,]*,[^,]*о[^,]*,'
    grep -ic "$pattern" *.txt | awk -F: '{sum+=$2} END {print "Всего строк:",sum}'
    grep -il "$pattern" *.txt
}

run_2_2() {
    grep -En ',([01][0-9]{3}|2000)$' *.txt
}

run_2_3() {
    find . -maxdepth 1 -type f -size -1024c -mmin -30 -ls
}

run_3_1() {
    cd "$poems"
    echo 'Есть кириллица'
    grep -l '[А-Яа-яЁё]' */*.txt
    echo 'Нет кириллицы'
    grep -L '[А-Яа-яЁё]' */*.txt
}

run_3_2() {
    cd "$poems"
    grep -cH '[!?][[:space:]]*$' */*.txt
}

run_3_3() {
    grep -Ehio '\b([[:alpha:]]+)[[:space:],]+\1\b' "$poems"/*/*.txt
}

run_3_4() {
    cd "$poems"
    find . -type f -name '*.txt' -size -1024c -printf '%s %p\n'
}

run_3_5() {
    cd "$poems"
    mkdir ../poems_backup
    find . -type f -name '*[А-Яа-яЁё]*.txt' -exec cp -v -t ../poems_backup -- {} +
    for f in ../poems_backup/*; do cmp "$f" "Russian/${f##*/}"; done
}
