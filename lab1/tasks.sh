compare() {
    local op
    if dpkg --compare-versions "$2" lt "$3"; then op='старее'
    elif dpkg --compare-versions "$2" gt "$3"; then op='новее'
    else op='совпадает с'; fi
    echo "$1 $2 $op $3"
}

run_1_1() {
    cat /etc/os-release /etc/astra_version
    lsb_release -a
    uname -r
    echo 'Docker использует ядро хоста или Linux VM Docker Desktop.'
    if ! stable=$(curl -fsSL --max-time 12 https://www.kernel.org/releases.json |
        python3 -c 'import json,sys;print(next(r["version"] for r in json.load(sys.stdin)["releases"] if r["moniker"]=="stable"))'); then
        echo 'kernel.org недоступен, использован снимок на 28.12.2026.'
        stable=7.3.11
    fi
    compare 'Linux (kernel.org)' "$(uname -r | cut -d- -f1)" "$stable"
    compare 'Astra Linux SE (astralinux.ru, 28.12.2026)' "$(cat /etc/astra_version)" 1.8.7
}

run_1_2() {
    man -P cat date | grep -E -- '--utc|%s '
    date -u
    seconds=$(date +%s)
    echo "Unix time = $seconds"
    printf 'Лет с 01.01.1970 UTC ≈ '
    bc <<< "scale=3; $seconds/(365.2425*24*3600)"
}

package_info() {
    apt-get install -y "$1"
    dpkg-query -W -f='${Package} ${Version}, ${Installed-Size} KiB\n' "$1"
}

run_1_3() {
    package_info tree
    apt-cache depends tree
}

run_2_1() {
    echo 'Пять интервалов по 5 с, Xvfb и программный OpenGL'
    timeout 30s xvfb-run -a stdbuf -oL glxgears > /tmp/gears || [[ $? == 124 ]]
    awk '
        BEGIN { print "Замер,FPS" }
        / FPS$/ && n < 5 {
            n++
            print n "," $(NF-1)
        }
        END {
            if (n != 5) exit 1
            print "Среднее,=AVERAGE(B2:B6)"
        }
    ' /tmp/gears > /tmp/fps.csv
    cat /tmp/fps.csv

    # Включаем формулы при импорте CSV в Calc.
    libreoffice --headless --infilter='CSV:44,34,76,1,,1033,false,true,false,false,false,0,true' \
        --convert-to ods --outdir /results /tmp/fps.csv
    test -s /results/fps.ods
    awk -F, 'NR >= 2 && NR <= 6 {sum += $2} END {printf "Среднее FPS = %.4f\n", sum/5}' /tmp/fps.csv
}

run_2_2() {
    KGV=Григорий
    export GROUP=ИВТ-51В
    echo "$KGV $GROUP"
    printenv GROUP
}

run_2_3() {
    alias lv='libreoffice --writer'
    alias
    alias lv >> "$HOME/.bashrc"
    script -qec "bash -ic 'alias lv'" /dev/null
}

run_3_1() {
    package_info htop
}

run_3_2() {
    DEPLOY_TIME=$(date +%s)
    export DEPLOY_TIME
    printenv DEPLOY_TIME | tee /tmp/deploy
}

run_3_3() {
    alias sysinfo='lsb_release -a; uname -r'
    alias sysinfo | tee /tmp/sysinfo
    bash -O expand_aliases -c $'source /tmp/sysinfo\nsysinfo'
}

run_3_4() {
    need run_3_2
    need run_3_3
    echo "export DEPLOY_TIME=$(cat /tmp/deploy)" >> "$HOME/.bashrc"
    cat /tmp/sysinfo >> "$HOME/.bashrc"
    script -qec "bash -ic 'sysinfo; printenv DEPLOY_TIME'" /dev/null
    grep -E '^(alias (sysinfo|lv)=|export DEPLOY_TIME=)' "$HOME/.bashrc" > /results/settings.bashrc
}
