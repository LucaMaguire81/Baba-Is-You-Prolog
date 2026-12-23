# Quality

This document describes the checks that run on every change and the known
limitations.

## Continuous integration

`.github/workflows/ci.yml` runs three jobs:

| Job | Tool | Scope |
| --- | --- | --- |
| Markdown lint | `markdownlint-cli2` | All Markdown files |
| Link check | `lychee` | All Markdown files |
| Prolog tests | `swi-prolog` | The three harnesses, via `prolog/run_all_tests.sh` |

The Prolog job installs `swi-prolog` and runs the harness. Since the harnesses
print their result but do not fail the process, `run_all_tests.sh` inspects the
output (`FAIL`, `failed`, `N failure(s)`) and exits non-zero if anything fails.

## Tests

`prolog/run_all_tests.sh` runs three harnesses:

- `validate_submission.pl` runs the shared checks against `baba.pl` only, with
  the engine's four predicates abolished.
- `corrector_tests.pl` reproduces the corrector's reported failures with
  `plunit`.
- `extra_tests.pl` adds around 90 edge cases and checks determinism.

## Repository hygiene

- The course statement (PDF) and the saved statement page are not published; the
  `.gitignore` also lists them so they cannot be added by accident.
- No generated data or build artefacts are committed.
- The personal repository has a clean history and does not include any external
  repository's history.

## Known limitations

- The level data is third party and is kept as delivered, under CC BY-NC-SA 4.0.
- `corrector_tests.pl` loads the engine rather than the submission, so it checks
  the engine's own predicates; the submission is covered by
  `validate_submission.pl` and `extra_tests.pl`.
- Playing the game is interactive, so it is not covered by CI.
