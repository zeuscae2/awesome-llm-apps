---
name: storyscope
description: Analyze fiction with StoryScope (jenna-russell/storyscope), a research pipeline that extracts 304 narrative features per story and classifies human-written vs AI-written fiction. Use when the user wants to analyze, compare, or detect AI authorship of stories, extract narrative features or templates, run the StoryScope pipeline, or use its pretrained XGBoost models.
---

# StoryScope

Research code for the paper "StoryScope: Investigating idiosyncrasies in AI fiction" (arXiv 2604.03136). MIT licensed.
Pipeline: story generation -> template extraction -> cross-source comparison -> feature discovery -> feature application -> classification + SHAP.

## Location

Expected install: `~/tools/storyscope` with a virtualenv at `~/tools/storyscope/.venv`.
Override with `$STORYSCOPE_HOME`. If missing, run `install-storyscope.sh` (shipped next to this file) or:

```bash
git clone https://github.com/jenna-russell/storyscope.git ~/tools/storyscope
cd ~/tools/storyscope && python -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt
```

Always activate the venv and run from the repo root: `cd "${STORYSCOPE_HOME:-$HOME/tools/storyscope}" && . .venv/bin/activate`.

## What is in the repo

- `storyscope/1_story_generation` ... `6_classification`: one module per stage, run as `python -m storyscope.<stage>.<module>`.
- `config/models.yaml`: provider and model per stage (openai, anthropic, vertex, huggingface).
- `scripts/run_pipeline.sh`: worked end-to-end example on the 100-prompt dev set. Read it before running stages by hand.
- `data/`: `stories_dev.parquet`, `storyscope_features.parquet` (304 features), `taxonomy.json`, `models/*.json` (pretrained XGBoost: binary and multiclass, narrative-only and full). Full dataset is on Hugging Face (`jjrussell10/storyscope`).

## Rules

1. **Costs money.** Stages 1, 2, 3, 4, 5 call paid LLM APIs (about 10 calls per story in stage 5). Before running any stage, state which provider/model it will use, roughly how many stories, and get the user's go-ahead. Start with a handful of stories, never the whole dev set.
2. **Keys** come from the environment: `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, or `GOOGLE_CLOUD_PROJECT` plus gcloud auth. Never write keys into files or commands; if one is missing, ask the user to export it.
3. **Model names in `config/models.yaml` go stale.** Check them against the provider before the first run and edit a copy of the config, not the original.
4. **Check flags with `--help`** (`python -m storyscope.<stage>.<module> --help`) rather than guessing. Stages support `--resume`, `--parallel`, `--output-dir`, `--config`.
5. Write outputs under a project-local `outputs/` directory, not inside the StoryScope repo.
6. Use the pretrained models in `data/models/` for detection questions when the user has no labeled data: apply the taxonomy to the story (stage 5), encode with `storyscope/utils/feature_encoder.py`, then predict.
7. Report results with their limits: the 93.2% human-vs-AI macro-F1 is on the paper's corpus (five specific LLMs, ~5,000-word stories). Do not present a single story's score as proof of AI authorship.

## Typical tasks

- **Analyze one story:** extract template (stage 2), apply taxonomy (stage 5), show the features that most separate it (SHAP outputs / `taxonomy.json`).
- **Compare two sets of stories:** run stages 2 and 5 on both, then compare feature distributions.
- **Reproduce paper numbers:** use `data/storyscope_features.parquet` with stage 6 (`train_classifier`, `shap_analysis`). No API calls needed.
