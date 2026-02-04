# Project: [Project Name]

## Repository Context
This project lives at: ~/research/projects/[project-name]
Related library: ../../libraries/[library-name]

## Scientific Context
This project investigates [brief description]. See `proposal/proposal.tex` 
for full context.

**Current Phase**: [Exploration/Implementation/Analysis/Writing]
**Active Experiment**: See latest numbered directory in `experiments/` (e.g. `experiments/003-name/`)

## Dependencies
- [library-name]: ../../libraries/[library-name] (editable install)
- See requirements.txt for other dependencies

To install:
```bash
pip install -e ../../libraries/[library-name]
pip install -r requirements.txt
```

## Domain Knowledge
- Primary papers are in `knowledge/papers/` as markdown
- Key concepts and notes in `knowledge/notes/`
- When explaining results, reference domain terminology from these sources

## Workflow Commands
```bash
# Run an experiment (use your experiment number/name)
cd experiments/NNN-name && python main.py

# Run tests
pytest tests/

# Generate figures for paper
python experiments/NNN-name/generate_figures.py

# Run analysis notebooks
jupyter notebook notebooks/
```

## Running on HPC

The same repo runs on your laptop and on the cluster. Use the same code; only how you launch it changes.

**Submit an experiment (SLURM):**
```bash
./scripts/submit-experiment.sh 3        # by number (finds 003-name)
./scripts/submit-experiment.sh 003-name # or by full dir name
```
Edit `scripts/jobs/experiment.sbatch` for partition, time, memory, and account. The script submits from that experiment directory so the job’s cwd is correct.

**Run interactively on a login/node:**
```bash
cd experiments/NNN-name
export MPLBACKEND=Agg   # no display; required for matplotlib
python main.py
```

**Headless plotting:** On HPC there is no display. Set `MPLBACKEND=Agg` before importing matplotlib (the job template does this). In experiment code, if you add plotting, set the backend before the first matplotlib import when running in batch or on SSH:
```python
import os
if "DISPLAY" not in os.environ:
    os.environ.setdefault("MPLBACKEND", "Agg")
import matplotlib.pyplot as plt
```

**Sync to HPC:** Clone or rsync the repo; install deps in a venv or conda env on the cluster (same requirements.txt). Run experiments by number: `./scripts/submit-experiment.sh NNN-name` or interactive `python main.py` from the experiment dir after loading your env.

## Library Development Workflow

When you need to modify the library:

1. **Navigate to library**
```bash
   cd ../../libraries/[library-name]
```

2. **Create feature branch**
```bash
   git checkout -b feature/descriptive-name
```

3. **Develop with TDD**
   - Write tests in libraries/[library-name]/tests/
   - Implement in libraries/[library-name]/src/[library-name]/
   - Run: `pytest`

4. **Return to project to validate**
```bash
   cd ../../projects/[project-name]
   # Editable install means changes are already live
   # Run experiment to validate
```

5. **Commit in library**
```bash
   cd ../../libraries/[library-name]
   git commit -m "feat: Add feature description"
   gh pr create
```

6. **Track in project**
   - Comment on library PR with validation results
   - Update project issue tracking the library need
   - Close project issue when library feature is merged

## Code Organization

### experiments/
Scientific investigations using the library. Each experiment:
- Has a numbered directory (NNN-descriptive-name)
- Contains a README.md explaining the hypothesis/goal
- Imports and USES the library, doesn't extend it
- Generates results for papers

**Never** implement new library features here. If you find yourself writing
reusable code in an experiment, STOP and:
1. Create an issue in this repo to track the need
2. Implement the feature in the library repo
3. Come back and use it

### src/project_utils/
Project-specific utilities that are:
- Reusable across multiple experiments
- NOT general enough for the library
- Specific to this project's datasets, conventions, or workflows

Examples: loading OUR datasets, OUR plotting style, OUR analysis patterns

### knowledge/
Papers and notes related to this project.
Claude can search these for domain knowledge.

### meetings/
Meeting transcripts, summaries, and prep documents.
Used for tracking progress and generating issues.

## Code Style
- Follow lab conventions in the library CLAUDE.md
- Scientific code prioritizes clarity over cleverness
- Always include docstrings explaining the physics/chemistry/biology
- Use type hints where helpful

## Analysis Patterns
- Always save raw data AND processed data separately
- Include metadata (git commit, parameters, timestamp) in result files
- Figures must be publication-ready (proper labels, units, etc.)
- Use consistent naming: `YYYYMMDD_experiment-name_description.png`

## Test-Driven Development
For EVERY new feature or bugfix in project_utils:
1. Write a failing test that correctly validates the desired functionality
2. Run the test to confirm it fails as expected
3. Write ONLY enough code to make the failing test pass
4. Run the test to confirm success
5. Refactor if needed while keeping tests green

## Meeting Workflow

### Before Meeting (Day Before)
```bash
# Generate meeting prep document
./scripts/prep-meeting.sh

# Review and edit the generated prep document
# Claude gives you a starting point, but YOU own the narrative
```

### After Meeting
```bash
# Save transcript
# Save to meetings/transcripts/YYYY-MM-DD-meeting.txt

# Process transcript into issues
claude /meeting-processor meetings/transcripts/YYYY-MM-DD-meeting.txt

# This creates:
# - GitHub issues for action items
# - meetings/summaries/YYYY-MM-DD-summary.md with meeting notes
```

### Meeting Data Retention
- Keep ALL meeting artifacts (prep, transcript, summary)
- They form a searchable history of project evolution
- Claude can reference them to understand project context

## Experiments Organization

Each experiment should:
1. Have a clear README.md stating:
   - What hypothesis we're testing
   - Why this matters
   - What success looks like
   - (Optional: Background, Computational Details, Analysis, Next Steps—use for full reproducibility; a minimal README is fine for quick experiments.)
2. Have a config.yaml or similar for parameters
3. Save results with metadata
4. Generate figures with descriptive names

When starting a new experiment:
```bash
# Create new numbered directory
./scripts/new-experiment.sh "descriptive-name"

# This automatically:
# - Creates experiments/NNN-descriptive-name/
# - Creates README.md, main.py, config.yaml
```

## Version Control
- Commit frequently throughout development
- Use descriptive commit messages
- Don't commit large data files (use .gitignore)
- DO commit:
  - Code
  - Notebooks (clear outputs first)
  - Small result summaries
  - Figures for papers
- DON'T commit:
  - Large datasets
  - Temporary files
  - Experiment raw outputs (unless small)

## Creating Issues from Meetings

After processing meeting transcripts, issues are created with:
- `[EXPERIMENT]` - New experiments or parameter sweeps
- `[ANALYSIS]` - Data analysis tasks
- `[LIBRARY]` - Changes needed in the library
- `[DOCUMENTATION]` - Paper writing, documentation updates
- `[INFRASTRUCTURE]` - Setup, CI/CD, tooling

Work through high-priority issues first.

## Notes
- Test output MUST BE PRISTINE TO PASS
- If logs contain expected errors, capture and test them
- Never ignore test failures - they're YOUR responsibility
- Document non-obvious decisions in code comments