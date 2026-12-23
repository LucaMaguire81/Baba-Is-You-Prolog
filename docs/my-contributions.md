# Contributions

This is an individual project: the second practical project of the PFL course at
FEUP, submitted by Lucas Tavares (`up202407709`).

## What the author wrote

- **`prolog/baba.pl`**, the submission: the four predicates the assignment left
  open (`game_won/1`, `game_lost/1`, `handle_sink/2`, `handle_defeat/2`) and the
  helper predicates they use.
- **The test harness**: `tests.pl`, `checks.pl`, `validate.pl`,
  `validate_submission.pl`, `corrector_tests.pl`, `extra_tests.pl` and
  `run_all_tests.sh`. These reproduce the corrector's reported failures, add
  around 90 edge cases, and check determinism.

## What comes from elsewhere

- **`prolog/baba_base.pl`**, the game engine, and the project statement come from
  the PFL course at FEUP.
- **`prolog/baba_levels.pl`**, the level data, is adapted from Baba Is You Demake
  by ooooggll, under CC BY-NC-SA 4.0.

## What this repository adds

Beyond the course deliverable, this repository adds English documentation, a
single runner for the three harnesses, and continuous integration that installs
SWI-Prolog and runs the whole harness on every change.
