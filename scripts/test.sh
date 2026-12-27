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

xcodebuild test "${ARGS[@]}"
