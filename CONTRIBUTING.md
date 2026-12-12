# Contributing

Thanks for helping improve the JUDU API specification.

## What this repository is

An unofficial, evidence-backed TypeSpec/OpenAPI description of the HTTP and
WebSocket behavior of the JUDU 1.10.0 Android client. It is **not** an official
API and is not affiliated with JUDU or Susisiekimo paslaugos.

## Ground rules

- Every operation, path, parameter, request field and response field needs
  evidence in `evidence/endpoints.json` or `evidence/gateway-operations.json`.
- Do not invent server requiredness, enums, defaults, status codes or complete
  response schemas. Prefer an explicit open object over a guessed shape.
- Keep gateway targets in `evidence/gateway-operations.json` and `GATEWAY.md`;
  they are not OpenAPI paths.
- Never commit credentials, tokens, raw private responses, APKs, `libapp.so` or
  disassembly dumps.
- Authenticated validation is allowed only for read-only calls and only with the
  account owner's consent. No purchases, activation/transfer, parking sessions,
  profile changes or account mutations.

## Adding or changing an operation

1. Add or update the catalog record in `evidence/endpoints.json` first:
   method, path, host, auth, request fields, response disposition and evidence.
2. Add the matching `@route`, `@tag`, `@summary`, `@useAuth` and `x-source`
   extension in `routes/*.tsp`.
3. Add or update shared models in `models/*.tsp`.
4. Run:

   ```bash
   npm run check
   ```

5. Format TypeSpec:

   ```bash
   npx tsp format "**/*.tsp"
   ```

## Gateway targets

Read-only MTIS partner calls proxied through `/api/app-curl-gateway` are tracked
in `evidence/gateway-operations.json`. Each target records its wire body model
and repository return type; `GATEWAY.md` documents both. `scripts/check.mjs`
enforces that the two stay in sync.

## Runtime probes

- Unauthenticated `OPTIONS`/`GET`/empty-body `POST` probes are fine.
- Authenticated probes are read-only and require the owner's consent.
- Record the exact status and `Allow` header.
- Do not attempt credential stuffing, account creation or destructive writes.

## Pull requests

- Keep changes focused on one domain or one evidence update.
- Include the `npm run check` output in the PR description.
- Call out anything still unknown instead of hiding it.
