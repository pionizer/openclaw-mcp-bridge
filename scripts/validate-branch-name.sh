#!/usr/bin/env bash
set -euo pipefail
# Branch naming convention validator (PIO-494)
# Single source of truth — called by both pre-commit hooks and CI.
# Accepts BRANCH from env (CI path) or detects from git (pre-commit path).
# NOTE: This pattern is DUPLICATED in pionizer/pi-infra
# (.github/workflows/ci-shared.yml, validate-branch step).
# CI can't cross-repo checkout private repos, so the inline copy is the
# remote safety net. Keep both in sync when branch type rules change.

BRANCH="${BRANCH:-$(git rev-parse --abbrev-ref HEAD 2>/dev/null)}"

if [[ -z "${BRANCH}" ]]; then
  echo "ERROR: Could not determine branch name (no BRANCH env var, no git repo)"
  exit 1
fi

# Exempt branches
case "${BRANCH}" in
  main|master|HEAD) exit 0 ;;
  dependabot/*|bugbot/*|renovate/*) exit 0 ;;
  *) ;;
esac

# Exempt Pionizer agent automated branches (quark batch, higgs digest, etc.)
if [[ "${BRANCH}" =~ ^pi-[a-z]+/(quark|higgs|photon|neutrino|omega)/ ]]; then
  exit 0
fi

PATTERN='^pi-[a-z]+/(([a-z]+/)?(feat|fix|chore|docs|infra)/[a-z]{2,5}-[0-9]+-[a-z0-9]([a-z0-9-]*[a-z0-9])?)$'

if [[ ! "${BRANCH}" =~ ${PATTERN} ]]; then
  echo "ERROR: Branch '${BRANCH}' does not match required naming convention."
  echo ""
  echo "Expected: pi-<instance>/[<agent>/]<type>/<prefix>-<number>-<slug>"
  echo ""
  echo "  type must be one of: feat | fix | chore | docs | infra"
  echo ""
  echo "  Common mistakes:"
  echo "    incident/ → use docs/"
  echo "    refactor/ → use chore/"
  echo "    test/     → use chore/"
  echo "    revert/   → use fix/"
  echo ""
  echo "Examples:"
  echo "  pi-oliver/charm/feat/pio-372-webhook-worker"
  echo "  pi-oliver/docs/pio-397-branch-enforcement"
  echo "  pi-oliver/fix/pio-494-branch-naming-hook"
  exit 1
fi
