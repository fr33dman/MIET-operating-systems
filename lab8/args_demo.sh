#!/usr/bin/env bash
echo "Количество: $#"
echo "Скрипт: $0"
i=1
for arg in "$@"; do
    echo "$i: $arg"
    ((i+=1))
done
