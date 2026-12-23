#!/usr/bin/env bash
#
# Runs the three Prolog test harnesses and exits non-zero if any case fails.
# The harnesses print PASS/FAIL lines but do not fail the process, so this
# script inspects their output and aggregates the result.
#
#   validate_submission.pl  engine with the four predicates abolished, loading
#                           only the submission (baba.pl)
#   corrector_tests.pl      plunit reproduction of the corrector's failures
#   extra_tests.pl          edge-case harness for the submission
#
# Usage: ./run_all_tests.sh
set -uo pipefail

cd "$(dirname "$0")"

status=0

echo "== validate_submission.pl =="
out="$(swipl -q -g run_checks -t halt validate_submission.pl 2>&1)"
echo "$out"
if echo "$out" | grep -qE '^(FAIL|ERROR)'; then
  echo "::error::validate_submission.pl reported failures"
  status=1
fi

echo
echo "== corrector_tests.pl =="
out="$(swipl -q -g run_tests -t halt corrector_tests.pl 2>&1)"
echo "$out"
if echo "$out" | grep -qiE 'failed|error'; then
  echo "::error::corrector_tests.pl reported failures"
  status=1
fi

echo
echo "== extra_tests.pl =="
out="$(swipl -q -g run_extra -t halt extra_tests.pl 2>&1)"
echo "$out"
if echo "$out" | grep -qE '^[1-9][0-9]* failure\(s\)\.$' || echo "$out" | grep -qE '^ERROR'; then
  echo "::error::extra_tests.pl reported failures"
  status=1
fi

echo
if [ "$status" -eq 0 ]; then
  echo "All Prolog harnesses passed."
else
  echo "Some Prolog harnesses failed."
fi
exit "$status"
