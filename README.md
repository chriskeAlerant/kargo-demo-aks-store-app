# Kargo Demo AKS Store App

Minimal application-source repository for a Kargo continuous promotion demo.

This repository starts with placeholder implementations for the three promoted
AKS Store services:

- `store-front`
- `product-service`
- `order-service`

Each service is intentionally small, builds as a container image, exposes HTTP
health/version endpoints, and reads its deployed version from `APP_VERSION`.
The service directories are designed to be replaced later with the matching
source from `Azure-Samples/aks-store-demo`.

## Services

Each service exposes:

- `GET /` - service identity and version
- `GET /version` - version JSON
- `GET /healthz` - liveness probe endpoint
- `GET /readyz` - readiness probe endpoint

## Release Images

The workflow at `.github/workflows/release-images.yaml` builds and pushes all
three promoted images to GHCR using the same semantic version tag.

Run it from GitHub Actions with a version such as:

```text
v1.0.0
```

The pushed images are:

- `ghcr.io/<owner>/kargo-demo-store-front:<version>`
- `ghcr.io/<owner>/kargo-demo-product-service:<version>`
- `ghcr.io/<owner>/kargo-demo-order-service:<version>`

The workflow uses `GITHUB_TOKEN` with `packages: write` permission.
