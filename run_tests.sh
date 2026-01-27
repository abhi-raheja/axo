#!/bin/bash
# Axo Test Runner Script
# Run this script to execute all unit tests via xcodebuild

set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

# Clean up any previous test results
rm -rf TestResults.xcresult 2>/dev/null || true

echo "============================================"
echo "        Axo Test Suite"
echo "============================================"
echo ""

echo "[1/3] Building Axo..."
xcodebuild build \
  -project Axo.xcodeproj \
  -scheme Axo \
  -destination 'platform=macOS' \
  -quiet 2>&1

echo ""
echo "[2/3] Running Tests..."
xcodebuild test \
  -project Axo.xcodeproj \
  -scheme Axo \
  -destination 'platform=macOS' \
  -enableCodeCoverage YES \
  -resultBundlePath ./TestResults.xcresult \
  2>&1 | while IFS= read -r line; do
    # Colorize test output
    if [[ "$line" == *"Test Case"*"passed"* ]]; then
      echo -e "\033[32m$line\033[0m"
    elif [[ "$line" == *"Test Case"*"failed"* ]]; then
      echo -e "\033[31m$line\033[0m"
    elif [[ "$line" == *"** TEST"* ]]; then
      echo -e "\033[1m$line\033[0m"
    else
      echo "$line"
    fi
  done

echo ""
echo "[3/3] Coverage Report..."
if [ -d "TestResults.xcresult" ]; then
  xcrun xccov view --report TestResults.xcresult 2>/dev/null || echo "Coverage report not available"
else
  echo "No test results found"
fi

echo ""
echo "============================================"
echo "        Test Run Complete"
echo "============================================"
