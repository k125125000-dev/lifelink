# OpenAPI and mock client

The F0 contract source is `docs/openapi.yaml`. `mobile/lib/core/api/lifelink_api.dart` is a narrow fake-backed adapter for its `getHealth` and `getPublicSummary` operations; all public totals are nullable and the fake marks itself `sampleData: true` rather than inventing live data. Feature phases must extend the YAML first, then generate the transport/model client from that contract and retain a fake adapter for tests. Generation is intentionally not run in this environment because OpenAPI Generator tooling is not installed.
