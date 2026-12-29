run_1_1() {
    ps -ef
    pstree -p
    bash -c 'ps -o pid,ppid,comm,args -p "$$,$PPID"; echo "PPID bash = PID родителя = $PPID"'
    top -bn1 | sed -n '1,14p'
    printf q | script -qec 'htop' /dev/null > /tmp/htop
    echo 'htop запущен в псевдотерминале и закрыт клавишей q. pstree показывает дерево процессов.'
}

run_1_2() {
    echo "PID bash = $$"
    cd "/proc/$$"
    tr '\0' ' ' < cmdline
    echo
    ls -l cwd exe
    grep -E '^(Name|State|Pid|PPid|Threads|VmRSS):' status
}

run_1_3() {
    ls -hal "/proc/$$/fd"
    cat /dev/zero >/dev/null &
    pid=$!
    trap 'kill "$pid"' EXIT
    sleep 0.2
    ls -hal "/proc/$pid/fd"
    echo 'Стандартный вывод — дескриптор 1, направлен в /dev/null.'
}

run_2_1() {
    python3 "$root/lab5/terminal.py" message
}

run_2_2() {
    cat /dev/zero | sleep 100000 &
    reader=$!
    parent=$BASHPID
    sleep 0.1
    writer=$(pgrep -P "$parent" -x cat)
    trap 'kill "$writer" "$reader"' EXIT
    ls -l "/proc/$writer/fd" "/proc/$reader/fd"
    [[ $(readlink "/proc/$writer/fd/1") == "$(readlink "/proc/$reader/fd/0")" ]]
    echo 'stdout cat и stdin sleep связаны одним каналом. sleep не читает, после заполнения буфера cat ждёт.'
}

run_2_3() {
    cat /dev/zero >/dev/null &
    pid=$!
    trap 'kill "$pid"' EXIT
    sleep 0.1
    grep '^sysc' "/proc/$pid/io"
    timeout 0.3 strace -qq -p "$pid" -e trace=read,write -s 4 -o /tmp/calls || [[ $? == 124 ]]
    if ! grep -E '^(read|write)\(' /tmp/calls | sed -n '1,6p'; then
        echo 'Эмулятор amd64 не декодировал вызовы. Сравните счётчики syscr и syscw до и после.'
    fi
    grep '^sysc' "/proc/$pid/io"
    echo 'cat читает нули из /dev/zero и записывает их в /dev/null.'
}

run_3_1() {
    python3 "$root/lab5/terminal.py" signals
}

run_3_2() {
    python3 "$root/lab5/terminal.py" close
}

run_3_3() {
    cpu=$(awk '/Cpus_allowed_list/{split($2,a,/[-,]/);print a[1]}' /proc/self/status)
    taskset -c "$cpu" cat /dev/zero >/dev/null &
    pid=$!
    taskset -c "$cpu" cat /dev/zero >/dev/null &
    rival=$!
    trap 'kill "$pid" "$rival"' EXIT
    top -bn2 -d 1 -p "$pid,$rival" | tail -3
    renice 10 -p "$pid"
    top -bn2 -d 1 -p "$pid,$rival" | tail -3
    echo 'Оба процесса конкурируют за один CPU. Чем выше NI, тем ниже приоритет.'
}

run_3_4() {
    python3 "$root/lab5/terminal.py" cron
}
