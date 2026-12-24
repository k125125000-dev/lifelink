#!/usr/bin/env bash
# Runs a CI command; on failure repeats the relevant output as error annotations,
# so results are readable through the GitHub API. Exit status is preserved.
# Usage: run.sh "<title>" command [args...]
title="$1"; shift
log="$(mktemp)"
"$@" 2>&1 | tee "$log"
status=${PIPESTATUS[0]}
summary="$(grep -E 'What went wrong|^e: |FAILURE:|> |(^|[[:space:]])(error|warning|info) [-•]|\[E\]|Error:|The following|^Found |_test\.dart[ :][0-9]+|overflowed|Exception|Expected:|Actual:|Failing tests|Some tests failed|All tests passed|[0-9]+ issues? found|^[[:space:]]*/.*_test\.dart:|^Changed ' "$log" | sed -E 's#/home/runner/work/[^/]+/[^/]+/##g' | cut -c1-260)"
case "$title" in "Verify formatting") summary="$(cat "$log")" ;; esac
case "$title" in Build*) summary="$(sed -n '/What went wrong/,/Run with --stacktrace/p' "$log" | head -60)" ;; esac
[ -n "$summary" ] || summary="$(tail -n 40 "$log" | cut -c1-260)"
level=error; [ "$status" -eq 0 ] && level=notice
[ "$status" -eq 0 ] && summary="$(tail -n 4 "$log" | cut -c1-260)"
printf '%s\n' "$summary" | head -c 34000 | split -C 3600 - "$log.part."
n=0
for part in "$log".part.*; do
  n=$((n + 1)); [ "$n" -le 9 ] || break
  body="$(sed -e 's/%/%25/g' -e 's/\r/%0D/g' "$part" | awk '{printf "%s%%0A", $0}')"
  echo "::$level title=$title $n (exit $status)::$body"
done
exit "$status"
