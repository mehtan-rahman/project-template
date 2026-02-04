#!/bin/bash
#SBATCH --job-name=exp
#SBATCH --output=results/logs/slurm-%j.out
#SBATCH --error=results/logs/slurm-%j.err
#SBATCH --time=01:00:00
#SBATCH --partition=normal
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
# Uncomment and set if your cluster requires:
# #SBATCH --account=your-project
# #SBATCH --mail-user=you@example.com
# #SBATCH --mail-type=END,FAIL

# Headless plotting on HPC (no display)
export MPLBACKEND=Agg

# Job is submitted from experiment dir (scripts/submit-experiment.sh NNN-name), so cwd is correct
mkdir -p results/logs
PYTHON="${PYTHON:-$(command -v python3 || command -v python)}"

echo "Running experiment in $(pwd)"
echo "Started at $(date)"
"$PYTHON" main.py
echo "Finished at $(date)"
