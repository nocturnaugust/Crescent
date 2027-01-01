#!/bin/sh
# Crescent test runner: compiles each test to an x86-64 executable with
# crescentc and compares what it prints (stdout and stderr) with the .out file.
#   CRESCENTC  the compiler to use (default: ../bin/crescentc)
cd "$(dirname "$0")"
CC=${CRESCENTC:-../bin/crescentc}
bin=$(mktemp /tmp/crtest.XXXXXX)
pass=0; fail=0
for f in *.cres errors/*.cres; do
  exp="${f%.cres}.out"
  got=$($CC "$f" -o "$bin" 2>&1 && "$bin" 2>&1)
  if [ "$got" = "$(cat "$exp")" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $f"; echo "$got" | diff "$exp" - | head -10; fi
done
rm -f "$bin"
echo "native: $pass passed, $fail failed"
[ $fail -eq 0 ]
