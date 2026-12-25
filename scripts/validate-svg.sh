#!/bin/bash
# Validates that all SVG files in the repository are well-formed and not damaged.
# Exits with a non-zero status if any SVG is invalid.

set -euo pipefail

ERRORS=0
COUNT=0

while IFS= read -r -d '' file; do
  COUNT=$((COUNT + 1))
  echo "Checking: $file"

  # 1. Check the file is well-formed XML
  if ! xmllint --noout "$file" 2>/dev/null; then
    echo "  ERROR: '$file' is not well-formed XML (file may be damaged or corrupt)."
    ERRORS=$((ERRORS + 1))
    continue
  fi

  # 2. Check the root element is <svg>
  ROOT_ELEMENT=$(xmllint --xpath "name(/*)" "$file" 2>/dev/null || true)
  if [ "$ROOT_ELEMENT" != "svg" ]; then
    echo "  ERROR: '$file' root element is <$ROOT_ELEMENT>, expected <svg>."
    ERRORS=$((ERRORS + 1))
    continue
  fi

  echo "  OK"
done < <(find . -name "*.svg" -not -path "./.git/*" -print0)

if [ "$COUNT" -eq 0 ]; then
  echo "No SVG files found."
  exit 0
fi

if [ "$ERRORS" -gt 0 ]; then
  echo ""
  echo "SVG validation failed: $ERRORS file(s) have errors."
  exit 1
fi

echo ""
echo "All SVG files are valid."
