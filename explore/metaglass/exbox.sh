#!/bin/bash
export DIR=$1; t=$2; shift 2
printf '%s\n' "$@" | xargs -P 4 -I{} bash -c 'o="{}"; n=$(echo $o | tr " " _); s=$(date +%s); timeout '$t' ./target/release/search-second box $o --out $DIR --threads 1 >$DIR/log-$n 2>&1; echo "$o exit $? $(( $(date +%s)-s ))s"'
