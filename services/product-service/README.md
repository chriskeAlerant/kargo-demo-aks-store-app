# product-service

Placeholder service for the Kargo AKS Store demo.

Build locally:

```sh
docker build --build-arg APP_VERSION=v1.0.0 -t product-service:v1.0.0 .
docker run --rm -p 8080:8080 product-service:v1.0.0
```

Endpoints:

- `GET /`
- `GET /version`
- `GET /healthz`
- `GET /readyz`
