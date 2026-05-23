# Kargo Demo AKS Store App

Minimal application-source repository for a Kargo continuous promotion demo.

This repository contains placeholder implementations for the three promoted AKS
Store services:

- `store-front`
- `product-service`
- `order-service`

Each service builds as a container image, exposes HTTP health/version endpoints,
and reads its deployed version from `APP_VERSION`. The service directories are
small on purpose so they can later be replaced with the matching source from
`Azure-Samples/aks-store-demo`.

## Services

Each service exposes:

- `GET /` - service identity and version
- `GET /version` - version JSON
- `GET /healthz` - liveness probe endpoint
- `GET /readyz` - readiness probe endpoint

## Release Streams

The demo now has two independent release streams.

Frontend stream:

- Workflow: `.github/workflows/release-frontend.yaml`
- Builds only `store-front`
- Pushes `ghcr.io/<owner>/kargo-demo-store-front:<version>`
- Kargo promotes this image independently

Backend bundle stream:

- Workflow: `.github/workflows/release-backend-bundle.yaml`
- Builds `product-service` and `order-service` with the same version
- Pushes `ghcr.io/<owner>/kargo-demo-product-service:<version>`
- Pushes `ghcr.io/<owner>/kargo-demo-order-service:<version>`
- Kargo promotes both backend images together as one Freight

Both workflows require semantic tags matching:

```text
^v[0-9]+\.[0-9]+\.[0-9]+$
```

Manual Freight Assembly stream:

- Workflow: `.github/workflows/release-service.yaml`
- Builds exactly one selected service
- Used by the GitOps repository's `manual-freight` scenario
- Enables mixed-version Freight Assembly in the Kargo UI

## Trigger Releases

From the GitHub UI, open Actions and run either `Release frontend` or `Release
backend bundle` with a version such as `v1.0.4`.

Using GitHub CLI:

```sh
gh workflow run release-frontend.yaml \
  --repo chriskeAlerant/kargo-demo-aks-store-app \
  -f version=v1.0.4

gh workflow run release-backend-bundle.yaml \
  --repo chriskeAlerant/kargo-demo-aks-store-app \
  -f version=v1.2.1
```

For the manual Freight Assembly scenario, build each service independently:

```sh
gh workflow run release-service.yaml \
  --repo chriskeAlerant/kargo-demo-aks-store-app \
  -f service=store-front \
  -f version=v1.0.7

gh workflow run release-service.yaml \
  --repo chriskeAlerant/kargo-demo-aks-store-app \
  -f service=product-service \
  -f version=v1.3.2

gh workflow run release-service.yaml \
  --repo chriskeAlerant/kargo-demo-aks-store-app \
  -f service=order-service \
  -f version=v1.1.9
```

Expected images:

```text
frontend-only release:
  ghcr.io/chriskealerant/kargo-demo-store-front:v1.0.4

backend-bundle release:
  ghcr.io/chriskealerant/kargo-demo-product-service:v1.2.1
  ghcr.io/chriskealerant/kargo-demo-order-service:v1.2.1
```

For the first kind-based demo, make the GHCR packages public. Private GHCR
packages require imagePullSecrets in the cluster.

Initial `v1.0.0` images for the Helm defaults can be created with:

```sh
./scripts/release-initial-images.sh
```

After running the workflows, check the expected image manifests:

```sh
./scripts/check-ghcr-images.sh
```

The older `.github/workflows/release-images.yaml` workflow is retained only as a
fallback for building all three images with the same version. It is not the main
demo path.
