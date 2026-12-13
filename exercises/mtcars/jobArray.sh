#!/bin/bash
cat "mtcars${SLURM_ARRAY_TASK_ID}.csv"|cut -d',' -f7,11|grep ',3$'|cut -d',' -f1 > "out${SLURM_ARRAY_TASK_ID}.csv"
