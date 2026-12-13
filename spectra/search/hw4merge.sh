#!/bin/bash
set -euo pipefail

if (( $# )); then
    files=("$@")
else
    shopt -s nullglob
    files=([0-9]*.csv)
fi

if (( ${#files[@]} == 0 )); then
    echo "No input CSV files found." >&2
    exit 1
fi

for file in "${files[@]}"; do
    if [[ ! -f "$file" || ! -r "$file" ]]; then
        echo "Cannot read input file: $file" >&2
        exit 1
    fi
done

temporary=$(mktemp .hw4best100.XXXXXX)
trap 'rm -f "$temporary"' EXIT

LC_ALL=C sort -t, -k1,1g -- "${files[@]}" |
    awk 'NR <= 100' > "$temporary"

mv -- "$temporary" hw4best100.csv
echo "Wrote $(wc -l < hw4best100.csv) rows to hw4best100.csv"
