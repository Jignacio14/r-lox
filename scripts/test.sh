#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "Running tests..."
ruby test/scanner_test.rb

echo "Running RuboCop (layout)..."
bundle exec rubocop --only Layout

echo "Running RuboCop (static analysis)..."
bundle exec rubocop --except Layout

echo "All checks passed."
