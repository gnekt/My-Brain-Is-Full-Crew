#!/usr/bin/env bash
# Deterministic skill eval tests (auto-discovered by tests/run.sh)
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
RUNNER="$ROOT/tests/evals/run-skill-evals.py"

test_skill_frontmatter_and_dispatcher_coverage() {
  python3 "$RUNNER" --mode structure
}

test_skill_trigger_no_collisions() {
  python3 "$RUNNER" --mode collisions
}

test_skill_trigger_evals_deterministic() {
  python3 "$RUNNER" --mode triggers
}
