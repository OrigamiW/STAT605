#!/bin/bash
set -euo pipefail

if [[ "${1,,}" != "true" ]]; then
    echo "Count jobs did not all succeed." >&2
    exit 1
fi

exec ./post.sh real_sorted
