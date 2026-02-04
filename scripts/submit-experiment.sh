#!/bin/bash
# Submit an experiment to the cluster (SLURM).
# Usage: ./scripts/submit-experiment.sh <number-or-dir> [sbatch options...]
#
# Examples: ./scripts/submit-experiment.sh 3
#           ./scripts/submit-experiment.sh 003
#           ./scripts/submit-experiment.sh 003-my-experiment
#
# Run from project root. Edit scripts/jobs/experiment.sbatch for partition, time, resources.

set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <number-or-dir> [sbatch options...]"
    echo "Example: $0 3    # or 003, or 003-my-experiment"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
EXP_ARG="$1"
shift
TEMPLATE="$SCRIPT_DIR/jobs/experiment.sbatch"
EXPERIMENTS_DIR="$PROJECT_ROOT/experiments"

# If argument is just a number, find the experiment dir that starts with NNN-
if [[ "$EXP_ARG" =~ ^[0-9]+$ ]]; then
    NNN=$(printf "%03d" "$((10#$EXP_ARG))")
    MATCH=$(find "$EXPERIMENTS_DIR" -maxdepth 1 -type d -name "${NNN}-*" 2>/dev/null | head -1)
    if [ -n "$MATCH" ]; then
        EXP_DIR="$MATCH"
    else
        echo "Error: no experiment found for number $EXP_ARG (looked for ${NNN}-*)"
        exit 1
    fi
elif [ -d "$EXPERIMENTS_DIR/$EXP_ARG" ]; then
    EXP_DIR="$EXPERIMENTS_DIR/$EXP_ARG"
elif [ -d "$EXP_ARG" ]; then
    EXP_DIR="$(cd "$EXP_ARG" && pwd)"
else
    echo "Error: experiment not found: $EXP_ARG"
    exit 1
fi

if [ ! -f "$TEMPLATE" ]; then
    echo "Error: Job template not found: $TEMPLATE"
    exit 1
fi

cd "$EXP_DIR"
sbatch "$TEMPLATE" "$@"
