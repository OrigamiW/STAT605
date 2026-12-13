#!/bin/bash
set -euo pipefail
export LC_ALL=C

tr '[:upper:]' '[:lower:]' < "$1" \
 | sed -e 's/[[:punct:]]//g' \
 | sed -e 's/[[:space:]]/\n/g' \
 | grep -v '^ *$' \
 | sort > "$(basename "$1").sorted"
