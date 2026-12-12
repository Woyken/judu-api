# JUDU API — agent working agreement

This repository is an unofficial TypeSpec/OpenAPI description of the **JUDU
1.10.0 Android client** (`com.judu`, versionCode 148). It is generated from
static analysis of the shipped Flutter AOT binary, not from a server contract.

## Objective

Reach complete, verifiable coverage of every HTTP route and realtime channel
that the client can call. "Complete" means:

1. Every operation discovered in the client is present in
   `evidence/endpoints.json` and `routes/*.tsp`.
2. Every operation has a method, path, authentication disposition, request
   shape, and response disposition grounded in evidence.
3. `npm run check` passes.
4. New findings are added without guessing. A shape that cannot be traced stays
   a typed open object with an "unknown shape" note rather than an invented
   field or an unresolved response.

## Source material

Local research directory (not committed): `${RESEARCH:-/tmp/opencode/judu-analysis}`.

- `judu-1.10.0-base.apk`, `judu-1.10.0-arm64.apk` — original inputs. Never commit.
- `arm64_x/lib/arm64-v8a/libapp.so` — Dart AOT snapshot.
- `libapp.strings.txt` — all printable strings (`strings -a -n 3`).
- `blutter-out/` — Blutter disassembly when available:
  - `asm/` per-library pseudo-disassembly with Dart symbols.
  - `objs.txt`, `pp.txt` — object pool dumps (class names, fields, literals).
- Blutter source: `${BLUTTER:-/tmp/opencode/blutter}` (patched for this engine).

Key Blutter findings (already verified):

- `ApiClient.makeGatewayRequest(url, body, method)` posts to
  `https://core.judu.lt/api/app-curl-gateway` with the JSON body
  `{"url": <target>, "body": <string>, "method": <http method>, "authenticated": 2}`.
- Most `api/partner/...` string literals are **gateway targets**, not directly
  reachable routes on `core.judu.lt`. Do not add them as OpenAPI paths. Track
  them in `evidence/gateway-operations.json` and `GATEWAY.md`. The exceptions are
  direct calls, confirmed individually in disassembly.
- `api/judu/...` string literals are direct HTTPS calls to
  `mtis2.m-transportas.lt` made by `algo_api._post(..., domain: ...)` or
  `feedback_provider`. `api/partner/user/PhoneNumberDetect` and
  `api/notifications/{fcmToken}` are also direct calls to mtis2 (the former over
  plain HTTP).
- `api-algo/...`, `/api/shelters`, `/api/disabled-parking`, `/api/user-car/...`,
  auth, `/mtis-authorization`, and `/api/app-curl-gateway` are direct HTTPS calls
  to `core.judu.lt`.
- Per-operation host is recorded in `x-host`; OpenAPI paths are host-relative.

If the files are gone, re-extract from the APK:

```bash
RESEARCH=${RESEARCH:-/tmp/opencode/judu-analysis}
mkdir -p "$RESEARCH"
unzip -o /path/to/base.apk 'assets/flutter_assets/*' -d "$RESEARCH/base_x"
unzip -o /path/to/arm64.apk -d "$RESEARCH/arm64_x"
strings -a -n 3 "$RESEARCH/arm64_x/lib/arm64-v8a/libapp.so" \
  > "$RESEARCH/libapp.strings.txt"
```

## Provenance rules

- A path literal is evidence of a URL fragment only. It does not prove the HTTP
  method, base URL, request fields, auth, response status, or response body.
- Trace how the value is used: `api_actions.dart`, `algo_api.dart`,
  `mtis_api_gateway.dart`, `pal_api.g.dart` and the repositories/providers that
  call them.
- Do not infer server requiredness, enums, defaults, nullability, or status
  codes from UI labels or field names.
- Every operation in `evidence/endpoints.json` needs a `source` object naming
  the Dart file and symbol/hex offset. Add a short `evidence` sentence.
- Runtime probes are limited to `OPTIONS`, `GET`, and empty-body `POST` requests
  without credentials. Authenticated read-only probes require the account
  owner's consent and must not perform purchases, activation/transfer, parking
  sessions, profile changes or account mutations. Record the exact status and
  `Allow` header. Do not attempt credential stuffing or create accounts.
- Never commit tokens, credentials, raw private responses, or APK binaries.

## Base URLs and constants

Confirmed by string literals and runtime probes:

- HTTP API: `https://core.judu.lt`; second API host `https://mtis2.m-transportas.lt`
- Route prefixes: `/api/...` and `/api-algo/...`
- Live vehicle WebSocket: `wss://avl.judu.lt:5001/ws/vehicles`
- Map style: `https://maps.judu.lt/styles/bright/style.json`
- Third-party company registry: `https://rekvizitai.vz.lt/api-xml/`
- Auth request headers observed in the client: `Authorization: Bearer <token>`,
  `X-App-Version`, `X-App-Platform`, `Content-Type: application/json`
- Unauthenticated protected routes answer `401 {"code":401,"message":"JWT Token not found"}`.
- Unknown routes answer Laravel HTML `404`; wrong methods answer `405` with an
  `Allow` header.
- The compiled document declares two `@server` entries (core and mtis2). It cannot
  express scheme variants or hosts without a server entry, so `x-host` remains the
  authoritative destination of every operation; `scripts/check.mjs` enforces it.

## Repository layout

- `main.tsp` — service declaration and imports.
- `routes/*.tsp` — one file per domain: auth, user, mobility, notifications, mtis,
  gateway, external. Add new files and import them from `routes/index.tsp`.
- `models/*.tsp` — shared request/response models. Keep all properties optional
  unless the path parameter itself is required by HTTP.
- `evidence/endpoints.json` — canonical operation catalog. Must match the
  compiled OpenAPI exactly (operationId, method, path).
- `scripts/check.mjs` — validates catalog coverage, uniqueness, and the
  no-invented-requiredness rule.
- `EVIDENCE.md` — human-readable method, scope, and current findings.

## Workflow per iteration

1. Re-read `evidence/endpoints.json` and list covered operations.
2. Search for new routes:
   ```bash
   RESEARCH=${RESEARCH:-/tmp/opencode/judu-analysis}
   grep -oE '(/)?api[a-zA-Z0-9_./(){}-]*' "$RESEARCH/libapp.strings.txt" | sort -u
   grep -RIn "api-algo\|api/partner\|api/judu\|wss://" "$RESEARCH/blutter-out/asm" | head -100
   ```
3. For each candidate, find the caller and confirm method/path/body/auth.
4. Probe route existence with `curl -sS -i -X OPTIONS https://core.judu.lt<path>`
   (and one empty-body POST/GET when OPTIONS is not conclusive).
5. Add a catalog record first, then the route and models.
6. Run `npm run check`.
7. Commit with a message listing the operations added.

## Authorized authenticated validation

The project owner may supply account credentials for deeper validation. Use them
only for read-only calls (no purchases, activation/transfer, parking sessions,
profile/account mutations). Keep credentials and tokens in owner-only temporary
files outside the repository; never print, commit, or quote them. Store only
field names, wire types, and redacted shape observations in `evidence/`.

## Quality bar

- `npm run check` must pass before an iteration is considered done.
- Do not duplicate an operation under two operationIds.
- Do not add speculative endpoints. A string that looks like a path but is
  never passed to an HTTP client is not an endpoint.
- Request body and query fields must carry a concrete scalar type; `unknown` is
  rejected by `scripts/check.mjs`. If a response shape cannot be traced, use a
  typed open model (`Record<unknown>`) with an "unknown shape" evidence note.
  Do not use an unresolved response model.
- Keep TypeSpec formatting consistent (`npx tsp format "**/*.tsp"`).
