people=(finn jake bmo marceline)
create_users() {
    groupadd adventuretime
    for u in finn jake; do
        adduser --quiet --no-create-home --disabled-password --gecos '' --shell /bin/bash "$u"
        install -d -o "$u" -g "$u" -m 750 "/home/$u"
    done
    for u in bmo marceline; do
        useradd -m -U -s /bin/bash "$u"
    done
    for u in "${people[@]}"; do
        usermod -aG adventuretime "$u"
        id "$u"
        getent passwd "$u"
        test -d "/home/$u"
    done
    getent group adventuretime
}

as() {
    runuser -u "$1" -- "${@:2}"
}

deny() {
    if as "$@"; then
        echo "Неожиданно разрешено: $*" >&2
        return 1
    fi
    echo "Отказ, как ожидалось: $*"
}
