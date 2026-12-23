# Baba Is You in Prolog

A single-player [Baba Is You](https://hempuli.com/baba/) engine written in
SWI-Prolog. This repository contains the completed submission (four core
predicates) and a test harness that validates it against the corrector's
expectations.

[![CI](https://github.com/LucaMaguire81/Baba-Is-You-Prolog/actions/workflows/ci.yml/badge.svg)](https://github.com/LucaMaguire81/Baba-Is-You-Prolog/actions/workflows/ci.yml)

Baba Is You is a puzzle game where the rules are themselves blocks on the board:
placing the words `BABA IS YOU` and `FLAG IS WIN` makes Baba controllable and the
flag the goal. The engine re-reads the rules from the board after every move.

![Baba Is You in Prolog](img/hero.png)

## What is implemented

The PFL project starts from a working engine (`baba_base.pl`) with four
predicates left open. This repository implements them:

- `game_won/1` : the player wins when an object with the `you` property shares a
  cell with an object that has the `win` property.
- `game_lost/1` : the player loses when no object type has the `you` property, or
  the board holds no object of a type that has it.
- `handle_sink/2` : a `sink` object sharing its cell with anything else is
  removed; a lone `sink` or a cell without one is unchanged.
- `handle_defeat/2` : in a cell with a `defeat` object, the `you` objects are
  removed and everything else (including the `defeat` object) stays.

## Features

- The four predicates implemented with small, deterministic helper predicates.
- A test harness with three runners and around 100 cases, covering the sample
  unit tests, the corrector's reported failures, edge cases and determinism.
- The full engine with 32 levels, so the game can be played.

## Tech stack

- [SWI-Prolog](https://www.swi-prolog.org/) (developed against 11.0.3)

## How to run

Play the game (choose a board from 1 to 13):

```bash
cd prolog && swipl baba_base.pl
```

Then type `start.` at the prompt and use `wasd` to move and `u` to undo.

## Tests

Run every harness from `prolog/`:

```bash
cd prolog && ./run_all_tests.sh
```

The script runs the three harnesses and exits non-zero if any case fails:

- `validate_submission.pl` loads the engine, abolishes its own four predicates
  and loads only `baba.pl`, so the results come exclusively from the submission.
- `corrector_tests.pl` reproduces, with `plunit`, the failures the corrector
  reported.
- `extra_tests.pl` adds around 90 edge cases, including determinism checks
  ("succeeded nondet" counts as a failure in the corrector).

![Engine, submission and tests](img/gallery.png)

## Project structure

```text
Baba-Is-You-Prolog/
├── prolog/
│   ├── baba.pl                  # the submission (four predicates + helpers)
│   ├── baba_base.pl             # game engine (provided by the course)
│   ├── baba_levels.pl           # level data (third party, see attribution)
│   ├── tests.pl                 # hand-built test boards
│   ├── checks.pl                # shared checks used by the validators
│   ├── validate.pl              # runs checks against the engine
│   ├── validate_submission.pl   # runs checks against the submission only
│   ├── corrector_tests.pl       # plunit reproduction of the corrector failures
│   ├── extra_tests.pl           # edge-case harness
│   └── run_all_tests.sh         # runs the three harnesses
├── docs/                        # English documentation
├── img/                         # images for this README
└── .github/workflows/ci.yml     # continuous integration
```

## Design decisions and trade-offs

- **Determinism.** The corrector rejects a predicate that succeeds but leaves
  choice points ("succeeded nondet"). The cuts and the structure of the helpers
  are there to keep `game_won/1`, `game_lost/1`, `handle_sink/2` and
  `handle_defeat/2` deterministic. The harness checks this explicitly.
- **Objects, not text.** The internal cell representation distinguishes objects
  (`name/o`) from text (`name/t`). Only objects count for the rules, so a `baba`
  word on a cell with a `flag` object is not a win. The predicates test `Name/o`
  only.
- **`you` may be several names.** `property(you, Names)` can list more than one
  object (`BABA AND KEKE IS YOU`), so a helper collects every `you` name before
  removing them in `handle_defeat/2`.
- **A lone sink survives.** `handle_sink/2` requires the cell to hold at least
  two pieces (`Cell = [_,_|_]`), which is what makes a `sink` object on its own
  stay on the board.
- **Why a separate harness.** The engine's sample tests are not enough: the
  corrector uses more cases and checks determinism. The harness reproduces the
  reported failures and adds edge cases, so a change to the submission can be
  checked before submitting.

## Documentation

- [Architecture](docs/architecture.md): the engine, the submission and the
  harness.
- [Features](docs/features.md): the contract of each predicate.
- [Contributions](docs/my-contributions.md): what the author wrote.
- [Quality](docs/quality.md): the checks that run on every change.

## Attribution

- The game engine (`baba_base.pl`), the project statement and the level format
  come from the **PFL course at FEUP**.
- The level data (`baba_levels.pl`) is adapted from **Baba Is You Demake v1.4.3
  by ooooggll**, licensed under
  [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).
- Baba Is You was created by **Hempuli**.

The submission (`baba.pl`) and the test harness are the author's own work.

## License

Released under the MIT License. See [LICENSE](LICENSE). The third-party engine
and level data remain under their own terms.
