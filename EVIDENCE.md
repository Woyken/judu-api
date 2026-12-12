# Evidence and scope

## What this is

An unofficial description of the HTTP and WebSocket behavior of the JUDU
1.10.0 Android client. It is built from the client binary and bounded
unauthenticated probes. It is not a claim about the server's complete contract.

## Inputs

- `com.judu` 1.10.0 (versionCode 148), base APK SHA-256 recorded in
  `evidence/app.json`.
- Flutter/Dart AOT snapshot `libapp.so` (Dart 3.13.4, product, compressed
  pointers, arm64).
- Blutter 3.13.4 disassembly and object-pool dumps.

## Method

1. Enumerate string literals and Dart symbols in `libapp.so`.
2. Trace each candidate URL fragment to its HTTP client call site in
   `data/api/api_actions.dart`, `data/api/algo_api.dart`,
   `data/api/mtis_api_gateway.dart`, or `data/api/pal_api.g.dart`.
3. Record the method, path, parameters, request body construction, auth header
   handling, and response consumption in `evidence/endpoints.json`.
4. Confirm route existence and allowed methods only with unauthenticated
   probes. Protected routes normally return 401 before validation.
5. Compile the catalog into TypeSpec. Unknown response bodies remain
   `UnresolvedResponse`.

## Hosts

The compiled document has one `@server` (`https://core.judu.lt`), but not every
operation targets that host. Each operation records `x-host` (and the catalog
records `host`), because OpenAPI paths are host-relative:

- `https://core.judu.lt` — auth, user, shelters, `/api-algo/*`, gateway
- `http://core.judu.lt` — `/api-algo/park-and-ride` (the client uses `Uri.http`)
- `https://mtis2.m-transportas.lt` — notifications and `api/judu/*` account calls
- `http://mtis2.m-transportas.lt` — `api/partner/user/PhoneNumberDetect`

`api/partner/*` calls built with `makeGatewayRequest` or `GatewayRequest` are
posted inside `/api/app-curl-gateway` and are **not** OpenAPI paths. They are
tracked in `evidence/gateway-operations.json` and `GATEWAY.md`. The `api/judu/*`
calls in `algo_api.dart` are direct calls to `mtis2.m-transportas.lt`, not
gateway targets.

## Non-goals

- No authenticated account actions, purchases, parking sessions, or writes.
- No claims about server-required fields or enum domains.
- No reverse engineering of payment-provider or map-provider internals beyond
  the URLs the client calls.
