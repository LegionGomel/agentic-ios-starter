#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "xcodegen is required. Install it with: brew install xcodegen" >&2
  exit 1
fi

if [ ! -d "SpecBoard.xcodeproj" ] || [ "project.yml" -nt "SpecBoard.xcodeproj/project.pbxproj" ]; then
  echo "==> Generating SpecBoard.xcodeproj with XcodeGen"
  xcodegen generate
fi

UDID="$(python3 scripts/simulator_udid.py)"
echo "==> Running tests on iPhone simulator $UDID"

ARGS=(
  -project SpecBoard.xcodeproj
  -scheme SpecBoard
  -destination "platform=iOS Simulator,id=$UDID"
  -derivedDataPath .build/DerivedData
  -parallel-testing-enabled NO
)

if [ "${VERBOSE:-0}" != "1" ]; then
  ARGS+=(-quiet)
fi

LOG_FILE="${TMPDIR:-/tmp}/specboard-xcodebuild.log"

set +e
xcodebuild test "${ARGS[@]}" 2>&1 | tee "$LOG_FILE"
STATUS=${PIPESTATUS[0]}
set -e

if [ "$STATUS" -ne 0 ]; then
  echo "==> Test command failed with exit code $STATUS"
  SUMMARY=$(grep -E "error:|Testing failed|TEST (BUILD )?FAILED|BUILD FAILED|XCTAssert|Fatal error|Terminating app|Unable to find a destination|No available iPhone" "$LOG_FILE" \
    | head -25 | tr '\n' ' ' | cut -c1-1200)
  echo "::error title=SpecBoard tests failed::${SUMMARY}"
  exit "$STATUS"
fi
