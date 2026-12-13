#!/bin/bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
    echo "usage: hw4.sh <archive.tgz> [number of spectra for debugging]" >&2
    exit 1
fi

archive="$1"
data_dir="$(basename "$archive" .tgz)"
unset HW4_MAX_SPECTRA
if [[ $# -eq 2 ]]; then
    export HW4_MAX_SPECTRA="$2"
fi

tar -xzf "$archive"
Rscript hw4.R cB58_Lyman_break.fit "$data_dir"
