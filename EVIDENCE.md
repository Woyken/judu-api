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
5. Compile the catalog into TypeSpec. Every operation names a typed response
   model (or a typed array element); request body and query fields are typed.
   A response the client never reads uses `IgnoredResponse`.

Probe notes: `core.judu.lt` answers `OPTIONS` with `405` plus an `Allow` header.
`mtis2.m-transportas.lt` answers `OPTIONS` with `404` for the `api/judu/*` and
`api/notifications/*` paths, so those routes were confirmed with an empty-body
`POST` or a `GET` instead (401). A 404 on `core.judu.lt` would mean the path is not
served; none was observed for a catalogued path.

Typed shapes: each operation names a response model (or an array element model)
derived from the Dart `fromJson`/`fromMap`/`fromXml` method that consumes the
reply. Every property is optional; types come from the runtime checks in that
method (`String`, `int`, `bool`, `num`/`double`, `List`, `Map`, or a nested
model). Operations whose reply the client never reads use `IgnoredResponse`.
Open JSON bodies use `Record<unknown>` and carry an explicit evidence note.
`scripts/check.mjs` rejects an unresolved response, a response without a model,
and an `unknown` request body or query field.

## Hosts

The compiled document declares two `@server` entries to make the two primary hosts
visible:

- `https://core.judu.lt` — auth, user, shelters, `/api-algo/*`, gateway
- `https://mtis2.m-transportas.lt` — notifications and `api/judu/*` account calls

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
- `none`: no credentials are attached on this flow. The request uses
  `ApiClient._publicDio`, `package:http`, or the authenticated client with an
  explicit `extra: {useAuth: false}` opt-out. The opt-out is observed only for
  `ApplicationLogin` (`_login` 0xb6b260); `AuthInterceptor.onRequest` reads that
  option at 0xd22f90 before adding the header.
- `unknown`: the request is issued on the authenticated Dio instance, which
  attaches a stored bearer token, but no probe proved a server-side requirement.
  `AddFcmToken`, `DetectPhoneNumber`, `RequestPasswordReset`,
  `CheckPasswordResetCode`, `CompletePasswordReset` and
  `RegisterMtisAuthorization` all returned 400 validation errors rather than 401,
  so they stay `unknown` and carry no `@useAuth`.

## Realtime channel

The client opens one WebSocket, `wss://avl.judu.lt:5001/ws/vehicles`, and exchanges
a JSON subscribe message for protobuf `Envelope` snapshots. Framing, message types
and field numbers are documented in [REALTIME.md](REALTIME.md) and mirrored in
`channels[0].messages` of `evidence/endpoints.json`.

## Unresolved items

- The parking-zones database URL is read from the `api/partner/parking/config`
  response and passed to `ParkingZonesService`; host and path are server-controlled.
  The statically visible body models are documented in
  [PARKING-ZONES.md](PARKING-ZONES.md).
- Map tile source, sprite and glyph URLs are read from the style document served by
  `maps.judu.lt`, not from client literals.
- Firebase SDK transports (project `sisp-m-transportas`) are not app-level routes.
- Gateway target host resolution is server-side and unknown.
- The `https://experience.arcgis.com/experience/...` URL is loaded by
  `webview_page.dart` (0xbdeeac) and `app_drawer.dart` (0xbb1bb0) as in-app web
  content, not called as a data API by the client.
- Literals owned by plugins rather than the app (`api.mapbox.com`,
  `fonts.gstatic.com`, `itunes.apple.com/lookup`, `clarity.ms`,
  `sisp-m-transportas.firebaseio.com`) were not catalogued as operations.

## Authenticated read-only validation

On 2026-12-12 the project owner supplied a JUDU account for additional validation.
The login credentials and JWT were kept in owner-only temporary files outside the
repository and were never committed or printed. Only authenticated **read-only**
requests were made (profile/config, vehicles, stops, routes, schedules, fare
quotes, ticket/parking reads). No purchases, ticket activation/transfer, parking
sessions, profile changes, or account mutations were performed. Runtime evidence
is recorded as field-name/wire-type observations only; raw private responses and
identifier values are not published.

## Non-goals

- No authenticated account actions, purchases, parking sessions, or writes.
- No claims about server-required fields or enum domains.
- No reverse engineering of payment-provider or map-provider internals beyond
  the URLs the client calls.
