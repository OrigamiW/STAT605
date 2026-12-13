#!/bin/bash
cat MSN*.csv > allMSN.csv
cut -d',' -f3,4,5 allMSN.csv| sort -t',' -k3,3 -nr | head -n 1 > farthest.txt

echo "Mo Tu We Th Fr Sa Su" > delays.txt

for n in 1 2 3 4 5 6 7
do
    grep "^${n}," allMSN.csv | cut -d',' -f2 |
        Rscript -e 'x = scan("stdin", quiet=TRUE); cat(mean(x, na.rm=TRUE), " ", sep="")' >> delays.txt
done

echo >> delays.txt
