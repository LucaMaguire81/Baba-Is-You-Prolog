# Features

The repository implements the four predicates the PFL project left open and
validates them with a test harness. This document lists the contract of each
predicate and what the harness covers.

## The four predicates

### `game_won(+Board)`

Succeeds when some cell holds an object whose name has the `you` property and an
object whose name has the `win` property. Fails when either property has no
objects. Only objects count: a `you` word next to a `win` object is not a win.

- `[[baba/o, flag/o]]` with `you=[baba]`, `win=[flag]` : win.
- `[[baba/o]]` and `[[flag/o]]` in separate cells : no win.
- A single object that is both `you` and `win` : win.

### `game_lost(+Board)`

Succeeds when no object type has the `you` property, or the board holds no object
of a type that has it. An empty board is a loss.

- `[[rock/o]]` with `you=[baba]` : loss.
- `[[baba/o]]` with `you=[baba]` : no loss.
- `[[baba/t]]` (text only) : loss.

### `handle_sink(+Cell, -NewCell)`

When the cell holds an object with the `sink` property and anything else,
`NewCell` is `[empty/o]`. A lone `sink` object, or a cell without a `sink`
object, is returned unchanged.

- `[water/o, rock/o]` with `sink=[water]` : `[empty/o]`.
- `[water/o]` (sink alone) : unchanged.
- `[water/o, rock/t]` (sink plus text) : `[empty/o]`.

### `handle_defeat(+Cell, -NewCell)`

When the cell holds an object with the `defeat` property, `NewCell` is the cell
without the `you` objects; everything else, including the `defeat` object, stays.
Otherwise `NewCell` is `Cell`.

- `[baba/o, skull/o]` with `you=[baba]`, `defeat=[skull]` : `[skull/o]`.
- `[skull/o, baba/o, baba/t]` : `[skull/o, baba/t]` (text kept).
- `[baba/o]` when `baba` is both `you` and `defeat` : `[]`.

## Determinism

The corrector treats a predicate that succeeds but leaves choice points
("succeeded nondet") as a failure. The harness checks determinism with a
`call_cleanup/2` based helper, and the four predicates are written with cuts so
they commit to a single solution.

## The test harness

- **Sample cases** from the engine, run through `checks.pl`.
- **Corrector reproduction**: the failures the corrector reported, as `plunit`
  tests in `corrector_tests.pl`.
- **Edge cases** in `extra_tests.pl`: empty boards, text-only cells, two `you`
  types, self `you` and `win`, two `sink` types, no `you` rule, several
  `property(you, _)` facts, and wrong-output rejection.

`prolog/run_all_tests.sh` runs all three and aggregates the result.
