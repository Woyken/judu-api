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
   `data/api/mtis_api_gateway.dart`, `data/api/pal_api.dart`,
   `logic/services/parking_zones_service.dart`, or the `MapStyleProvider`
   closure in `main.dart`.
3. Record the method, path, parameters, request body construction, auth header
   handling, and response consumption in `evidence/endpoints.json`.
4. Confirm route existence and allowed methods only with unauthenticated
   probes. Protected routes normally return 401 before validation.
5. Compile the catalog into TypeSpec. Unknown response bodies remain
   `UnresolvedResponse`.

## Hosts

The compiled document declares two `@server` entries to make the two primary hosts
visible:

- `https://core.judu.lt` — auth, user, shelters, `/api-algo/*`, gateway
- `https://mtis2.m-transportas.lt` — notifications, `api/judu/*` account calls, `PhoneNumberDetect`

OpenAPI paths are host-relative, so those two servers cannot describe everything the
client does. **`x-host` is the authoritative destination of each operation** (the
catalog records it as `host`). It also carries:

- `http://core.judu.lt` — `/api-algo/park-and-ride` (the client uses `Uri.http`)
- `http://mtis2.m-transportas.lt` — `api/partner/user/PhoneNumberDetect`
- `https://maps.judu.lt` — the vector map style document fetched by `StyleReader`
- `https://rekvizitai.vz.lt` — third-party company-registry lookup during registration

`scripts/check.mjs` accepts exactly the two `@server` URLs and requires every
operation's `x-host` to equal its catalog `host`.

`api/partner/*` calls built with `makeGatewayRequest` or `GatewayRequest` are
posted inside `/api/app-curl-gateway` and are **not** OpenAPI paths. They are
tracked in `evidence/gateway-operations.json` and `GATEWAY.md`. The `api/judu/*`
calls in `algo_api.dart` are direct calls to `mtis2.m-transportas.lt`, not
gateway targets.

## Authentication disposition

- `bearer`: the client sends the request on the authenticated Dio instance
  (`ApiClient._dio`, whose interceptor adds `Authorization: Bearer <token>`) and an
  unauthenticated probe returned an auth challenge (401/302), so `@useAuth` is claimed.
- `none`: the request is made with `ApiClient._publicDio` or through
  `package:http` with no credentials.
- `unknown`: the client sends a bearer token but no probe proved a server-side
  requirement. `AddFcmToken` (400 on empty body) and `DetectPhoneNumber`
  (400 on empty body) stay `unknown` and carry no `@useAuth`.

## Unresolved items

- The parking-zones database URL is read from the `api/partner/parking/config`
  response and passed to `ParkingZonesService`; host and path are server-controlled.
- Map tile source, sprite and glyph URLs are read from the style document served by
  `maps.judu.lt`, not from client literals.
- Firebase SDK transports (project `sisp-m-transportas`) are not app-level routes.
- Gateway target host resolution is server-side and unknown.

## Non-goals

- No authenticated account actions, purchases, parking sessions, or writes.
- No claims about server-required fields or enum domains.
- No reverse engineering of payment-provider or map-provider internals beyond
  the URLs the client calls.
