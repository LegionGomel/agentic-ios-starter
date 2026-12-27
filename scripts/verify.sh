#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> Running unit + UI tests"
./scripts/test.sh

if command -v swiftlint >/dev/null 2>&1; then
  echo "==> Running SwiftLint"
  swiftlint lint --quiet
else
  echo "==> SwiftLint not installed; skipping lint"
fi

echo "==> Verification complete"
