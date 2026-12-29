#!/usr/bin/env bash
set -euo pipefail
[[ -f /.dockerenv && -f /opt/labs/run.sh && $EUID == 0 ]] || exit 1
if [[ $# != 2 || ! $1 =~ ^(create|delete)$ ]]; then
    echo "Использование: $0 create|delete файл.csv" >&2
    exit 2
fi
umask 077
registry=/root/lab8-users
mkdir -p "$registry"
valid_name='^[a-z_][a-z0-9_-]{0,30}$'
while IFS= read -r row || [[ -n $row ]]; do
    [[ -n $row ]] || continue
    IFS=';' read -r name password primary count groups label <<< "$row"
    primary=${primary#"${primary%%[![:space:]]*}"}
    IFS=, read -r -a extra <<< "$groups"
    if [[ ! $name =~ $valid_name || ! $primary =~ $valid_name || -z $password ||
          $password == *:* || $count != "${#extra[@]}" || $groups == *, ||
          ! $label =~ ^[0-9]+:[0-9]+:0x[0-9A-Fa-f]+:0x[0-9A-Fa-f]+$ ]]; then
        echo 'Неверная запись CSV' >&2
        exit 2
    fi
    record=$registry/$name
    if [[ $1 == delete ]]; then
        if [[ -f $record ]] && [[ $(id -u "$name") == "$(cat "$record")" ]]; then
            userdel -r "$name"
            rm "$record"
            echo "Удалён $name"
        else
            echo "Пропуск $name — нет записи о создании"
        fi
        continue
    fi
    if id "$name" >/dev/null 2>&1; then
        echo "$name уже существует" >&2
        continue
    fi
    for group in "$primary" "${extra[@]}"; do
        [[ $group =~ $valid_name ]] || exit 2
        getent group "$group" >/dev/null || groupadd "$group"
    done
    useradd -m -s /bin/bash -g "$primary" -G "$groups" "$name"
    id -u "$name" > "$record"
    printf '%s:%s\n' "$name" "$password" | chpasswd
    id "$name"
    echo "Метка $label для $name требует PARSEC и не применяется в Docker."
done < "$2"
