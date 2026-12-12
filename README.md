# JUDU API (unofficial, evidence-backed)

[![check](https://github.com/Woyken/judu-api/actions/workflows/check.yml/badge.svg)](https://github.com/Woyken/judu-api/actions/workflows/check.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Try it out](https://img.shields.io/badge/Try%20it%20out-GitHub%20Pages-2ea44f)](https://woyken.github.io/judu-api/)
![TypeSpec](https://img.shields.io/badge/TypeSpec-1.19-4B5563)
![OpenAPI](https://img.shields.io/badge/OpenAPI-3.0-6BA539)

An unofficial, evidence-backed **TypeSpec/OpenAPI description of the JUDU 1.10.0
Android client** (`com.judu`) for Vilnius public transport, tickets and parking.

> **Not an official API.** This project is not affiliated with JUDU or
> Susisiekimo paslaugos. It is reconstructed from the shipped Flutter AOT binary
> and read-only runtime observations. Response models are partial client-observed
> views, not a server contract.

## Coverage

| Area | Status |
| --- | --- |
| Direct HTTP operations | **40** across `core.judu.lt`, `mtis2.m-transportas.lt`, `maps.judu.lt` and `rekvizitai.vz.lt` |
| MTIS gateway targets | **27** proxied through `POST /api/app-curl-gateway` |
| Realtime channel | **1** WebSocket (`wss://avl.judu.lt:5001/ws/vehicles`) with 4 protobuf message types |
| Component schemas | **84** typed request/response models |

Covered domains: authentication, token refresh, MTIS registration, profile and
account config, saved vehicles, FCM tokens, public-transport stops/buses/routes,
stop boards, trip schedules, address search, reverse geocoding, bike lockers,
shelters, park-and-ride, parking fares/active parking/history/invoices, ticket
products/orders/activation/transfer/history/invoices, notifications, live vehicle
positions, map style, and the third-party company-registry lookup used during
registration.

## Hosts

| Host | Used for |
| --- | --- |
| `https://core.judu.lt` | auth, user, shelters, `/api-algo/*`, application gateway |
| `https://mtis2.m-transportas.lt` | `api/judu/*` account calls, notifications, phone detection |
| `http://core.judu.lt` | one legacy `/api-algo/park-and-ride` call |
| `http://mtis2.m-transportas.lt` | one legacy phone-detection call |
| `https://maps.judu.lt` | vector map style document |
| `https://rekvizitai.vz.lt` | company lookup during registration |
| `wss://avl.judu.lt:5001/ws/vehicles` | live vehicle positions |

OpenAPI paths are host-relative. The **authoritative host of every operation is
its `x-host` extension**, because the OpenAPI `servers` list cannot express
scheme variants or every host.

## Documentation

- [`EVIDENCE.md`](EVIDENCE.md) — method, provenance, scope and limitations
- [`GATEWAY.md`](GATEWAY.md) — gateway request bodies, wire envelopes and repository returns
- [`REALTIME.md`](REALTIME.md) — WebSocket handshake, subscribe frame and protobuf schema
- [`PARKING-ZONES.md`](PARKING-ZONES.md) — server-controlled parking-zones database body
- [`AGENTS.md`](AGENTS.md) — research and contribution rules for agents and humans
- [`evidence/endpoints.json`](evidence/endpoints.json) — canonical operation catalog
- [`evidence/gateway-operations.json`](evidence/gateway-operations.json) — canonical gateway-target catalog

## Quick start

```bash
npm install
npm run build      # compile TypeSpec to OpenAPI
npm run check      # compile + verify catalog/OpenAPI coverage
```

The compiled document is written to `tsp-output/openapi/openapi.yaml` and is not
committed.

## Try it out

A hosted API reference with live request testing is deployed to GitHub Pages:

**https://woyken.github.io/judu-api/**

`core.judu.lt` does not allow the GitHub Pages origin through CORS, so the UI
routes test requests through Scalar's public CORS proxy. Use a **short-lived test
token**, not a production credential. The `mtis2.m-transportas.lt` host allows the
Pages origin directly. Requests are sent to each operation's observed `x-host`,
not to the global server list. For browser testing, the two legacy `http://` calls
are sent over `https://` to the same host; the client-observed scheme remains
recorded in `x-host`.

To build the Pages artifact locally:

```bash
npm run pages
# writes docs/openapi.json for docs/index.html
```

## Repository layout

| Path | Purpose |
| --- | --- |
| `main.tsp` | service declaration, servers and auth scheme |
| `routes/` | operations grouped by domain |
| `models/` | shared request and response models |
| `evidence/` | provenance catalog, APK/runtime metadata, gateway targets |
| `scripts/` | coverage check, string extraction, route probing, Pages build |
| `docs/` | GitHub Pages Scalar API reference |
| `.github/workflows/` | CI |

## How it was built

- Flutter/Dart AOT binary (`libapp.so`, Dart 3.13.4, arm64) disassembled with
  Blutter; string table and object-pool dumps used for paths, symbols and fields.
- Every operation cites a Dart function/address in the catalog.
- Route existence confirmed with bounded unauthenticated probes.
- Additional models were filled from **read-only authenticated** responses with
  the account owner's consent. No purchases, activation/transfer, parking
  sessions, profile changes or account mutations were performed.
- Credentials, raw private responses and APK binaries are never committed.

## Limitations

- Response schemas describe fields the client reads or the wire exposes; they are
  not guaranteed complete server contracts.
- Gateway target host resolution is server-side and not encoded in the request.
- Some protobuf integer declarations and the `heading` unit are not proven.
- Responses the client never reads use a typed `IgnoredResponse`; the actual body
  is unknown.
- The parking-zones database URL is server-controlled; its shape is documented,
  but it is not a fixed endpoint.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Security reports: [`SECURITY.md`](SECURITY.md).

## License

[MIT](LICENSE) © 2026 Woyken
