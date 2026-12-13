#!/bin/bash
set -euo pipefail
export LC_ALL=C

input_dir="${1:-.}"

shopt -s nullglob
files=("$input_dir"/*.sorted)

if (( ${#files[@]} == 0 )); then
    echo "No .sorted files found in: $input_dir" >&2
    exit 1
fi

# Merge the sorted lists, count words, and sort by decreasing count.
sort -m -- "${files[@]}" | uniq -c | sort -nr > countsOfWords
