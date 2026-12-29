#!/usr/bin/env bash
threshold=${1:-80}
if [[ ! $threshold =~ ^[0-9]{1,3}$ ]] || (( 10#$threshold > 100 )); then
    echo 'Порог должен быть 0–100' >&2
    exit 2
fi

df -P | awk -v limit="$threshold" '
    NR > 1 && $5 + 0 > limit + 0 {
        print "Внимание:", $6, "заполнен на", $5
    }
'
