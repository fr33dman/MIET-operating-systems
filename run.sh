#!/usr/bin/env bash
set -euo pipefail
root=/opt/labs
[[ $PWD == "$root" && -f /.dockerenv && $1 =~ ^lab[1-8]$ ]] || exit 2
lab=$1
shift
mkdir /tmp/done
work=$HOME/Lab_2
lists=$work/top_lists
poems=$work/my_collection/poems

# Подготовка предыдущих шагов для отдельного запуска.
need() {
    if [[ ! -e /tmp/done/$1 ]]; then
        ( "$1" ) >/dev/null
        touch "/tmp/done/$1"
    fi
}

case $lab in
    lab3|lab4|lab8)
        bash lab2/create-data.sh >/dev/null
        rm "$lists/info.txt"
        if [[ $lab != lab8 ]]; then
            mkdir -p "$work/my_collection"
            cp -r lab2/my_collection/poems "$work/my_collection/"
        fi
        cd "$lists"
        ;;
    lab6|lab7) source lab6/users.sh ;;
esac
source "$root/$lab/tasks.sh"

for task in "$@"; do
    [[ $task =~ ^run_[1-9][0-9]*_[1-9][0-9]*$ ]] || exit 2
    echo
    echo "=== $lab / $task ==="
    ( "$task" )
    touch "/tmp/done/$task"
done
