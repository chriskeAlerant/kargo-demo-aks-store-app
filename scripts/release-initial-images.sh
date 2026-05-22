#!/usr/bin/env bash
set -euo pipefail

REPO=${GITHUB_REPOSITORY:-chriskeAlerant/kargo-demo-aks-store-app}
INITIAL_VERSION=${INITIAL_VERSION:-v1.0.0}

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}

run_workflow() {
  local workflow=$1
  local label=$2
  local output run_url run_id

  echo "Triggering $label ($workflow) with version=$INITIAL_VERSION"
  output=$(gh workflow run "$workflow" --repo "$REPO" -f "version=$INITIAL_VERSION")
  run_url=$(printf '%s
' "$output" | tail -n 1)
  run_id=${run_url##*/}

  if [[ ! "$run_id" =~ ^[0-9]+$ ]]; then
    echo "Could not determine run id from gh output:" >&2
    printf '%s
' "$output" >&2
    exit 1
  fi

  echo "Watching $label run: $run_url"
  gh run watch "$run_id" --repo "$REPO" --exit-status
}

need gh

run_workflow release-frontend.yaml "frontend initial image"
run_workflow release-backend-bundle.yaml "backend bundle initial images"

FRONTEND_VERSION="$INITIAL_VERSION" BACKEND_VERSION="$INITIAL_VERSION" "$(dirname "${BASH_SOURCE[0]}")/check-ghcr-images.sh"
