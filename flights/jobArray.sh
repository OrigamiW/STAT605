#!/bin/bash
set -e -o pipefail
year=$((1986+SLURM_ARRAY_TASK_ID))
wget "http://pages.stat.wisc.edu/~jgillett/DSCP/HPC/airlines/${year}.csv.bz2"
bzip2 -df "${year}.csv.bz2"
cut -d',' -f4,16,17,18,19 "${year}.csv" | grep '^[^,]*,[^,]*,MSN,' > "MSN${year}.csv"
rm "${year}.csv"
