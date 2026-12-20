#!/usr/bin/env bash
# Run the bats suite in bin/tests/, or the test files given.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
if (( $# == 0 )); then set -- bin/tests; fi
exec bats --recursive "$@"
