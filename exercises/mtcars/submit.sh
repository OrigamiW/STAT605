#!/bin/bash

mkdir -p slurm_out

jobId1=$(sbatch --partition short \
    --output="slurm_out/slurm-%A_%a.out" \
    --error="slurm_out/slurm-%A_%a.err" \
    getData.sh)
jobId1=$(echo $jobId1 | sed 's/Submitted batch job //')

# Run the three files in parallel
jobId2=$(sbatch --partition short \
    --array=1-3 \
    --output="slurm_out/slurm-%A_%a.out" \
    --error="slurm_out/slurm-%A_%a.err" \
    --dependency=afterok:$jobId1 \
    jobArray.sh)
jobId2=$(echo $jobId2 | sed 's/Submitted batch job //')

jobId3=$(sbatch --partition short \
    --output="slurm_out/slurm-%A_%a.out" \
    --error="slurm_out/slurm-%A_%a.err" \
    --dependency=afterok:$jobId2 \
    findLightest.sh)
