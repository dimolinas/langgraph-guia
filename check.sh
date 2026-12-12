#!/bin/bash
# Runs the notebooks from top to bottom in their containers, against the real model.
#   ./check.sh            the five guides
#   ./check.sh 2 4        only guides 2 and 4
#   ./check.sh --save 3   also writes the new outputs into the notebook
cd "$(dirname "$0")" || exit 1
save=no
if [ "$1" = "--save" ]; then save=yes; shift; fi
[ $# -eq 0 ] && set -- 1 2 3 4 5

# Its own project name and a free mail port, so it never disturbs a guide that is open.
export MAIL_PORT=0
compose() { docker compose -p langgraph-check "$@"; }
trap 'compose down -v >/dev/null 2>&1' EXIT

failed=0
for n in "$@"; do
  if [ "$save" = yes ]; then out="--inplace"; else out="--output-dir=/tmp"; fi
  start=$SECONDS
  if compose build -q "guide$n" && compose run --rm -T "guide$n" \
      jupyter nbconvert --to notebook --execute --ExecutePreprocessor.timeout=300 $out guide.ipynb >"/tmp/langgraph-check-$n.log" 2>&1
  then echo "guide $n: ok ($((SECONDS - start)) s)"
  else echo "guide $n: FAILED, see /tmp/langgraph-check-$n.log"; failed=1
  fi
done
exit $failed
