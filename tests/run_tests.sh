#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
EXIT_CODE=0

echo "========================================="
echo " Running Shell Tests (BATS)"
echo "========================================="
echo ""

for test_file in "$SCRIPT_DIR"/shell/*.bats; do
  echo "--- $(basename "$test_file") ---"
  if ! bats "$test_file"; then
    EXIT_CODE=1
  fi
  echo ""
done

echo "========================================="
echo " Running JavaScript Tests (Node.js)"
echo "========================================="
echo ""

for test_file in "$SCRIPT_DIR"/js/*.test.js; do
  echo "--- $(basename "$test_file") ---"
  if ! node --test "$test_file"; then
    EXIT_CODE=1
  fi
  echo ""
done

echo "========================================="
if [ $EXIT_CODE -eq 0 ]; then
  echo " All tests passed!"
else
  echo " Some tests failed!"
fi
echo "========================================="

exit $EXIT_CODE
