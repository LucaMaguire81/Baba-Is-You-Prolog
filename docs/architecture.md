# Architecture

The repository is small and has three parts: the game engine, the submission and
the test harness. All Prolog files live in `prolog/` so the relative `consult`
and `include` directives between them keep working.

## Repository layout

```text
Baba-Is-You-Prolog/
├── prolog/
│   ├── baba.pl                  # submission
│   ├── baba_base.pl             # engine (provided)
│   ├── baba_levels.pl           # level data (third party)
│   ├── tests.pl                 # test boards
│   ├── checks.pl                # shared checks
│   ├── validate.pl              # checks against the engine
│   ├── validate_submission.pl   # checks against the submission
│   ├── corrector_tests.pl       # plunit reproduction
│   ├── extra_tests.pl           # edge-case harness
│   └── run_all_tests.sh         # runs the three harnesses
├── docs/
├── img/
└── .github/workflows/ci.yml
```

## The engine

`baba_base.pl` is the provided engine. It reads a level with `board/2` and
`level_map/2`, prints the board with ASCII art, and runs the game loop. On every
move it:

1. Moves the `you` objects (`move/3`).
2. Re-reads the rules from the board (`update_properties/1`), filling the
   dynamic `property/2` and `changes/1` facts.
3. Applies object transformations (`change_board/2`).
4. Resolves cell interactions through `handle_overlaps/2`, which calls
   `handle_sink/2` and then `handle_defeat/2` for each cell.

The four predicates left open by the assignment are `game_won/1`, `game_lost/1`,
`handle_sink/2` and `handle_defeat/2`, together with the helpers they use.

## The submission

`baba.pl` defines the four predicates and four helpers:

- `you_names/1` collects every object name that currently has the `you`
  property, across all `property(you, _)` facts.
- `has_property_obj/2` is true when a cell holds an object whose name has a given
  property.
- `remove_you/3` removes the `you` objects from a cell, keeping the rest.
- `is_you/2` tests a single piece against the collected `you` names.

`validate_submission.pl` abolishes the engine's own definitions of the four
predicates and their helpers before loading `baba.pl`, so the harness exercises
the submission and nothing else.

## The test harness

- `tests.pl` holds hand-built boards, each isolating one situation, plus
  edge-case boards (empty board, text-only cells, two `you` types, and so on).
- `checks.pl` runs a list of `check/2` cases against a loaded implementation and
  prints `PASS` or `FAIL`.
- `validate.pl` runs `checks.pl` against the engine.
- `validate_submission.pl` runs `checks.pl` against the submission.
- `corrector_tests.pl` uses `plunit` to reproduce the failures the corrector
  reported.
- `extra_tests.pl` adds around 90 edge cases and checks determinism.
- `run_all_tests.sh` runs the three runners and fails if any case fails.

## Continuous integration

`.github/workflows/ci.yml` runs three jobs:

1. **Markdown lint** with `markdownlint-cli2`.
2. **Link check** with `lychee`.
3. **Prolog tests** on `ubuntu-latest`: installs `swi-prolog` and runs
   `prolog/run_all_tests.sh`, which exits non-zero if any harness reports a
   failure.
