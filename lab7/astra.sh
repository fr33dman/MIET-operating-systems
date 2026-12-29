# Функции для учебной Astra SE с включённым PARSEC и auditd.
# В Docker выводятся как инструкции, без записи в настройки ядра хоста.
audit_passwd() {
    sudo auditctl -w /etc/passwd -p rwa -k passwd_changes
    sudo chfn -f 'Finn Mertens' finn
    sudo ausearch -k passwd_changes -i
}

audit_auth() {
    # Выполнить от обычного пользователя и один раз ввести неверный пароль.
    su -c id jake || sudo aureport --auth --failed -i
}

levels() {
    pdp-id
    sudo userlev -r for_all 0
    sudo userlev -r secret 1
    sudo userlev -r very_secret 2
    sudo userlev -r very_important 3
    sudo usercat -r k1 0
    sudo usercat -r k2 1
    sudo pdpl-user -l 0:1 -c 0:0 finn
    sudo pdpl-user -l 0:2 -c 0:0 jake
    sudo pdpl-user -l 0:0 -c 0:k1 bmo
    sudo pdpl-user -l 0:0 -c 0:k2 marceline
}

labels() {
    sudo pdpl-file 3:0:k1,k2:ccnr /home/project
    sudo pdpl-file 1:0:0 /home/project/secret
    sudo pdpl-file 2:0:0 /home/project/very_secret
    sudo pdpl-file 0:0:k1 /home/project/k1
    sudo pdpl-file 0:0:k2 /home/project/k2
    pdp-ls -M /home/project
}

check_access() {
    pdp-id
    ls -l /home/project
    for d in /home/project/{secret,very_secret,k1,k2}; do
        echo "$d"
        (umask 007; echo "$USER" > "$d/$USER.test")
        for f in "$d"/*.test; do
            cat "$f"
            test -w "$f" && echo "Доступна запись в $f"
        done
    done
}

admin() {
    sudo usermod -aG sudo finn
    sudo pdpl-user -i 63 finn
    sudo pdpl-user finn
}
