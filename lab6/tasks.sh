mkdir -m 777 /home/lab6
cd /home/lab6

run_1_1() {
    create_users
}

run_1_2() {
    need run_1_1
    getent passwd "${people[@]}"
    echo 'passwd — логин, ссылка на shadow, UID, GID, комментарий, домашний каталог, оболочка.'
    getent group adventuretime "${people[@]}"
    echo 'group — имя, пароль группы, GID, дополнительные участники.'
    getent shadow "${people[@]}" | cut -d: -f1,3- | sed 's/:/:[скрыто]:/'
    echo 'shadow — логин, хеш или блокировка, день смены, минимум, максимум, предупреждение, неактивность, окончание, резерв.'
}

run_1_3() {
    need run_1_1
    chage -l finn
    local i=1
    for u in "${people[@]}"; do
        echo "$u"
        chage -m "$i" -M "$((30*i))" -W "$((2*i))" -E "$(date -d "+$i years" +%F)" "$u"
        chage -l "$u"
        ((i+=1))
    done
}

run_2_1() {
    need run_1_1
    as finn bash -c 'umask 027; echo "Привет от Finn" > file1.txt'
    ls -l file1.txt
    deny jake cat file1.txt
    deny bmo cat file1.txt
    usermod -aG finn jake
    as jake cat file1.txt
    deny jake test -w file1.txt
    deny bmo cat file1.txt
}

run_2_2() {
    need run_1_1
    install -m 660 -g adventuretime /dev/null file2.txt
    for u in "${people[@]}"; do
        as "$u" bash -c 'id -un >> file2.txt; tail -1 file2.txt'
    done
    ls -l file2.txt
}

run_2_3() {
    need run_1_1
    mkdir -m 777 dir1
    as finn touch dir1/a
    as jake rm -v dir1/a
    as finn touch dir1/a
    chmod +t dir1
    deny jake rm -f dir1/a
    as finn rm -v dir1/a
}

run_2_4() {
    need run_1_1
    install -d -g adventuretime -m 2777 dir2
    as finn touch dir2/a
    stat -c '%n %A %U:%G' dir2 dir2/a
    [[ $(stat -c %G dir2/a) == adventuretime ]]
}

run_3_1() {
    need run_1_1
    # Группа только читает. Именованные ACL разрешают запись участникам.
    install -d -g adventuretime -m 3750 /home/shared_dir
    cd /home/shared_dir
    setfacl -m u:finn:rwx,u:jake:rwx,u:bmo:rwx,d:u:bmo:rwx,d:g::r-x,d:o::--- .
    getfacl .
    as bmo test -w .
}

run_3_2() {
    need run_3_1
    cd /home/shared_dir
    as finn touch a
    as jake touch b
    stat -c '%n %A %U:%G' a b
    getfacl a b
    # Пишем в существующий файл без попытки создать его в sticky-каталоге.
    echo ACL | as bmo dd of=a conv=nocreat,notrunc status=none
    as bmo grep -x ACL a
    deny jake rm -f a
    deny bmo rm -f b
    [[ $(stat -c %G a) == adventuretime && $(stat -c %G b) == adventuretime ]]
}

run_3_3() {
    need run_3_2
    cd /home/shared_dir
    setfacl -x u:bmo,d:u:bmo .
    setfacl -x u:bmo a b
    getfacl . a
    as bmo cat a
    deny bmo test -w a
    deny bmo touch c
}
