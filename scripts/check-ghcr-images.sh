#!/usr/bin/env bash
set -euo pipefail

OWNER=${GITHUB_OWNER:-chriskeAlerant}
FRONTEND_VERSION=${FRONTEND_VERSION:-v1.0.4}
BACKEND_VERSION=${BACKEND_VERSION:-v1.2.1}

packages=(
  "kargo-demo-store-front"
  "kargo-demo-product-service"
  "kargo-demo-order-service"
)

images=(
  "ghcr.io/$OWNER/kargo-demo-store-front:$FRONTEND_VERSION"
  "ghcr.io/$OWNER/kargo-demo-product-service:$BACKEND_VERSION"
  "ghcr.io/$OWNER/kargo-demo-order-service:$BACKEND_VERSION"
)

cat <<NOTE
Checking GHCR images expected by the demo.

Frontend-only release:
  ${images[0]}

Backend-bundle release:
  ${images[1]}
  ${images[2]}

These packages should be public for the first kind-based demo. If they are
private, the cluster will need imagePullSecrets before workloads can pull them.
NOTE

check_package_visibility() {
  if ! command -v gh >/dev/null 2>&1; then
    echo "Skipping package visibility checks because gh is not installed."
    return 0
  fi

  local owner_type api_prefix package visibility
  owner_type=$(gh api "users/$OWNER" --jq .type 2>/dev/null || true)
  case "$owner_type" in
    Organization) api_prefix="orgs/$OWNER" ;;
    User) api_prefix="users/$OWNER" ;;
    *)
      echo "Skipping package visibility checks because owner type could not be resolved for $OWNER."
      return 0
      ;;
  esac

  echo
  echo "Checking GHCR package visibility via GitHub API"
  for package in "${packages[@]}"; do
    visibility=$(gh api "$api_prefix/packages/container/$package" --jq .visibility 2>/dev/null || true)
    if [[ -z "$visibility" ]]; then
      echo "UNKNOWN: $package is not visible via API yet. It may not exist or may require package permissions."
      continue
    fi
    if [[ "$visibility" == "public" ]]; then
      echo "OK: $package visibility is public"
    else
      echo "NOT PUBLIC: $package visibility is $visibility" >&2
      echo "Set this GHCR package to public before deploying to kind without imagePullSecrets." >&2
    fi
  done
}

check_image_manifests() {
  if ! command -v docker >/dev/null 2>&1; then
    cat <<'NOTE'

Docker is not available, so this script cannot inspect manifests directly.
Use the image list above, or install Docker and rerun this script.
NOTE
    return 0
  fi

  local failed=0 image
  for image in "${images[@]}"; do
    printf '
Checking %s
' "$image"
    if docker manifest inspect "$image" >/dev/null 2>&1; then
      echo "OK: manifest is reachable"
    else
      echo "MISSING OR PRIVATE: manifest is not reachable anonymously" >&2
      failed=1
    fi
  done

  if [[ "$failed" -ne 0 ]]; then
    cat <<'NOTE' >&2

One or more images could not be inspected. Common causes:
- the release workflow has not run yet,
- the tag is different from the expected demo version,
- the GHCR package is private instead of public.
NOTE
    return 1
  fi

  cat <<'NOTE'

All expected image manifests are reachable.
NOTE
}

check_package_visibility
check_image_manifests
