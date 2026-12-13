#!/bin/bash
set -euo pipefail
export LC_ALL=C

wget -O shakespeare.tar 'https://pages.stat.wisc.edu/~jgillett/DSCP/CHTC/wordCounting/shakespeare.tar'
tar -xf shakespeare.tar
ls shakespeare/*/* > plays.txt
