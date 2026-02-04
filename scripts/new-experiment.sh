#!/bin/bash
# Create a new experiment directory with template files
# Usage: ./scripts/new-experiment.sh "experiment-description"

set -e

# Portable in-place sed (macOS vs Linux)
_sed() { if [ "$(uname)" = "Darwin" ]; then sed -i '' "$@"; else sed -i "$@"; fi; }

if [ -z "$1" ]; then
    echo "Usage: $0 'experiment-description'"
    echo "Example: $0 'parameter-sweep'"
    exit 1
fi

# Get next experiment number (skip 000-example template)
cd experiments/
LAST_NUM=$(ls -d [0-9][0-9][0-9]-* 2>/dev/null | grep -v "^000-" | sort -n | tail -1 | cut -d- -f1)
if [ -z "$LAST_NUM" ]; then
    NEXT_NUM="001"
else
    NEXT_NUM=$(printf "%03d" $((10#$LAST_NUM + 1)))
fi

# Create experiment directory
EXP_NAME="${NEXT_NUM}-$1"
mkdir -p "$EXP_NAME"
cd "$EXP_NAME"

echo "Creating experiment: $EXP_NAME"

# Create directory structure
mkdir -p results/{data,figures,logs}

# Create README (structure matches experiments/001-example)
cat > README.md << 'EOF'
# Experiment NNN: Description

**Date Started**: DATE_PLACEHOLDER
**Status**: 🚧 In Progress

## Objective

[What hypothesis are we testing? What question are we trying to answer?]

## Background

[Why does this matter? What do we already know?]

## Methodology

### Approach
[How are we testing the hypothesis?]

### Key Parameters
- Parameter 1: [value/range]
- Parameter 2: [value/range]

### Computational Details
- System size: [details]
- Time steps: [details]
- Hardware: [HPC/local/etc]

## Expected Outcomes

[What would success look like? What results would confirm/refute hypothesis?]

## Results

### Summary
[High-level findings - to be filled after running]

### Figures

1. `results/figures/figure1.png` - [Description]
2. `results/figures/figure2.png` - [Description]

## Conclusions

[Was hypothesis confirmed/refuted? What did we learn?]

## Next Steps

[What experiments should follow from these results?]

## Notes

[Any issues, surprises, or observations during the experiment]
EOF

_sed "s/NNN/$NEXT_NUM/g" README.md
_sed "s/Description/$1/g" README.md
_sed "s/DATE_PLACEHOLDER/$(date +%Y-%m-%d)/g" README.md

# Create main.py (uses src/project_utils when present)
cat > main.py << 'EOF'
"""
Experiment NNN: Description

TODO: Add description of what this script does
"""

from pathlib import Path
import sys

# Add project root src for project_utils (see CLAUDE.md)
sys.path.insert(0, str(Path(__file__).parents[2] / "src"))
# from project_utils import data_loading, visualization  # uncomment when needed

# import library_name  # your library


def main():
    """Run the experiment."""
    print("Starting experiment...")

    results_dir = Path(__file__).parent / "results"
    results_dir.mkdir(exist_ok=True)

    # TODO: Implement experiment

    print("Experiment complete!")


if __name__ == "__main__":
    main()
EOF

_sed "s/NNN/$NEXT_NUM/g" main.py
_sed "s/Description/$1/g" main.py

# Create config.yaml
cat > config.yaml << 'EOF'
# Configuration for Experiment NNN

experiment:
  name: "Description"
  description: "Brief description"

parameters:
  # Add your parameters here
  param1: value1
  param2: value2

output:
  save_trajectory: false
  figure_format: "png"
  figure_dpi: 300
EOF

_sed "s/NNN/$NEXT_NUM/g" config.yaml
_sed "s/Description/$1/g" config.yaml

cd ..

echo ""
echo "✅ Created experiment: experiments/$EXP_NAME"
echo ""
echo "Next steps:"
echo "  cd experiments/$EXP_NAME"
echo "  vim README.md    # Fill in objectives"
echo "  vim main.py      # Implement experiment"
echo "  python main.py   # Run experiment"