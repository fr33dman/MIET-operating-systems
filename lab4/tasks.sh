rus="$poems/Russian/Жираф.txt"
eng="$poems/Foreign/Hamlet.txt"

run_1_1() {
    x=10
    echo hello | x=20
    echo "$x"
    echo 'Присваивание в конвейере выполняется в дочерней оболочке. Родитель сохранил x=10.'
}

run_1_2() {
    wc -m "$rus" "$eng"
    wc -c "$rus" "$eng"
    echo 'В UTF-8 русская буква занимает два байта, латинская из ASCII — один.'
}

run_2_1() {
    cut -d, -f1 *.txt
}

run_2_2() {
    cat *.txt | sort -t, -k3,3n
    cat *.txt | sort -t, -k3,3nr
}

run_2_3() {
    wc -lwc *.txt
    ls -l *.txt
    ls -ln *.txt | awk '{sum += $5} END {print "Сумма размеров в байтах:", sum}'
}

run_2_4() {
    # В GNU tr нет поддержки многобайтовых букв. Для кириллицы используем gawk.
    cat *.txt | tr '[:lower:]' '[:upper:]' | gawk '{print toupper($0)}'
}

run_2_5() {
    cut -d, -f3 *.txt | sort -n | uniq
    echo 'Повторяющиеся годы'
    cut -d, -f3 *.txt | sort -n | uniq -d
}

run_2_6() {
    sed 's/,/\t/g' *.txt
}

run_2_7() {
    sed -E '/^[^,]*,[^,]*[аА][^,]*,/d' films.txt
}

run_2_8() {
    for f in *.txt; do
        awk -F, '{sum+=$3} END {print FILENAME,sum/NR}' "$f"
    done
}

run_2_9() {
    awk -F, '$3<2000 {print $1; n++} END {print "Количество:",n+0}' music.txt
}

run_3_1() {
    sed -i "1s/\r*$/, $(date +%T), КГВ/" "$rus"
    head -n1 "$rus"
}

run_3_2() {
    sed -i -E 's/\b[Гг][[:alpha:]]*\b/MIET/g' "$poems"/*/*.txt
    grep -h MIET "$poems"/*/*.txt
}

run_3_3() {
    tr '[:upper:]' '[:lower:]' < "$eng" | tr -cs '[:alpha:]' '\n' |
        sort | uniq -c | sort -nr | sed -n '1p'
}

run_3_4() {
    awk 'FNR==1 && /^\*\*\*[[:space:]]*$/ {n++} END {print n+0}' "$poems"/*/*.txt
}

run_3_5() {
    cd "$poems"
    awk 'FNR==1 {print FILENAME, ($0 ~ /!/ ? "YES" : "NO")}' */*.txt
}

run_3_6() {
    mkdir -p /results/translated
    for f in "$poems"/Russian/*.txt; do
        sed -E 's/[[:alpha:]]+/&сла/g' "$f" > "/results/translated/${f##*/}"
    done
    head /results/translated/Жираф.txt
}

run_3_7() {
    awk 'NR==1 {
        sub(/\r$/,"")
        for(i=0;i<length($0)+4;i++) line=line "-"
        print line "\n| " $0 " |\n" line
    }' "$rus"
}
