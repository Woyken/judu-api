# JUDU API (unofficial, evidence-backed)

TypeSpec/OpenAPI description of the HTTP and WebSocket behavior of the **JUDU
1.10.0 Android client** (`com.judu`) for Vilnius public transport and parking.

> This is not an official API. It is reconstructed from the shipped Flutter AOT
> binary and unauthenticated route probes. Unknown response shapes are left
> explicitly open. See [EVIDENCE.md](EVIDENCE.md) and
> [AGENTS.md](AGENTS.md).

## What is covered

- Direct HTTP API on `https://core.judu.lt` (and plain HTTP for one `/api-algo` call)
- Algorithm/mobility service on `/api-algo/*`
- Direct MTIS calls to `mtis2.m-transportas.lt` (catalogued with per-operation `x-host`)
- Partner/MTIS requests proxied through `/api/app-curl-gateway` (targets and
  response shapes in [`GATEWAY.md`](GATEWAY.md), not OpenAPI paths)
- Server-controlled parking-zones body documented in
  [`PARKING-ZONES.md`](PARKING-ZONES.md)
- Live vehicle WebSocket on `wss://avl.judu.lt:5001/ws/vehicles`
  (see [`REALTIME.md`](REALTIME.md))

The canonical operation list lives in
[`evidence/endpoints.json`](evidence/endpoints.json). The compiled OpenAPI
document is written to `tsp-output/openapi/openapi.yaml`.

## Commands

```bash
npm install
npm run build      # compile TypeSpec to OpenAPI
npm run check      # compile + verify catalog/OpenAPI coverage
```

## Layout

| Path | Purpose |
| --- | --- |
| `main.tsp` | service declaration, servers, auth scheme |
| `routes/` | operations grouped by domain |
| `models/` | shared request/response models |
| `evidence/` | provenance catalog and APK/runtime metadata |
| `scripts/` | coverage check, string extraction, route probing |

## Scope and ethics

The analysis is read-only. It does not bypass authentication, perform purchases,
start parking sessions, or modify accounts. Runtime probes are limited to
unauthenticated requests that reveal route existence and allowed methods.
