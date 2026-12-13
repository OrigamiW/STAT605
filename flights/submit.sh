#!/bin/bash
set -e

mkdir -p slurm_out

jobId1=$(sbatch --partition short --array=1-22 \
    --output="slurm_out/array-%A_%a.out" \
    --error="slurm_out/array-%A_%a.err" \
    jobArray.sh)

jobId1=$(echo "$jobId1" | sed 's/Submitted batch job //')
echo "Array job: $jobId1"

sbatch --partition short \
    --dependency="afterok:$jobId1" \
    --output="slurm_out/summary-%j.out" \
    --error="slurm_out/summary-%j.err" \
    summarize.sh
