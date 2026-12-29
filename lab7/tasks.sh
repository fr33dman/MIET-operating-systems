source "$root/lab7/astra.sh"
create_users >/dev/null
project=/home/project

run_1_1() {
    file=/etc/pam.d/common-password
    grep '^password' "$file"
    sed -i '/pam_pwquality.so/cpassword requisite pam_pwquality.so retry=1 minlen=8 dcredit=-2 ucredit=-2 enforce_for_root' "$file"
    grep pam_pwquality "$file"
    # Контрольная смена на сложный пароль исключает отказ из-за неисправного PAM.
    printf 'finn:AzQ7!t4m%s\n' "$RANDOM" | chpasswd
    if printf 'finn:weak\n' | chpasswd; then
        echo 'Ошибка: слабый пароль принят' >&2
        return 1
    fi
    echo 'PAM отклонил слабый пароль.'
}

run_1_2() {
    echo '-w /etc/passwd -p rwa -k passwd_changes' > /etc/audit/rules.d/passwd.rules
    cat /etc/audit/rules.d/passwd.rules
    cp /etc/passwd /tmp/passwd.before
    chfn -f 'Finn Mertens' finn
    diff /tmp/passwd.before /etc/passwd || [[ $? == 1 ]]
    grep '^finn:.*Finn Mertens' /etc/passwd
    echo 'Правило записано. Аудит ядра проверяется в VM, в Docker правило не активируется.'
    declare -f audit_passwd
}

run_1_3() {
    printf 'jake:Qc6!sT29%s\n' "$RANDOM" | chpasswd
    if printf 'wrong\n' | as finn su -c id jake; then return 1; fi
    lastb -n 1 jake
    echo 'Проверка отчёта auditd в VM после неудачного su'
    declare -f audit_auth
}

run_2_1() {
    for d in "$project" "$project"/{secret,very_secret,k1,k2}; do
        install -d -m 2770 -g adventuretime "$d"
        for u in "${people[@]}"; do
            as "$u" bash -c 'echo "$USER" > "$1"; cat "$1"' _ "$d/$u"
        done
        ls -l "$d"
    done
}

run_2_2() {
    echo 'Требуется Astra SE с PARSEC. План для adminstd с высокой целостностью'
    declare -f levels
}

run_2_3() {
    need run_2_1
    echo 'В Docker нет PARSEC. Команды установки меток для VM'
    declare -f labels
}

run_2_4() {
    need run_2_3
    echo 'Ожидаемая матрица при входе с максимальной меткой. В Docker MAC не применяется.'
    echo 'Пользователь   secret  very_secret  k1  k2'
    echo 'finn           RW      —            —   —'
    echo 'jake           R       RW           —   —'
    echo 'bmo            —       —            RW  —'
    echo 'marceline      —       —            —   RW'
    echo 'Фактическая проверка в каждом сеансе VM'
    declare -f check_access
}

run_2_5() {
    usermod -aG sudo finn
    echo 'finn ALL=(root) NOPASSWD: /usr/bin/id -u' > /etc/sudoers.d/finn
    chmod 440 /etc/sudoers.d/finn
    visudo -cf /etc/sudoers
    as finn id
    uid=$(as finn sudo -n /usr/bin/id -u)
    echo "UID через sudo = $uid"
    [[ $uid == 0 ]]
    echo 'В VM дополнительно назначить целостность и войти в новый сеанс'
    declare -f admin
}

gpg_finn() {
    as finn gpg --batch --yes "$@"
}

run_3_1() {
    gpg_finn --pinentry-mode loopback --passphrase '' --quick-generate-key \
        'Finn <finn@lab.invalid>' rsa2048 sign,encr 1d
    gpg_finn --list-keys
}

run_3_2() {
    need run_3_1
    cd /home/finn
    as finn bash -c 'umask 077; echo "Учебная тайна" > secret.txt'
    gpg_finn --encrypt --recipient finn@lab.invalid --output secret.gpg secret.txt
    ls -l secret.*
}

run_3_3() {
    need run_3_2
    cd /home/finn
    gpg_finn --detach-sign -o secret.sig secret.txt
    gpg_finn --verify secret.sig secret.txt
}

run_3_4() {
    need run_3_2
    cd /home/finn
    gpg_finn --decrypt -o restored.txt secret.gpg
    diff -s secret.txt restored.txt
}
