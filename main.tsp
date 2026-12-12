import "@typespec/http";
import "@typespec/openapi";
import "@typespec/openapi3";
import "./models/common.tsp";
import "./models/requests.tsp";
import "./models/responses.tsp";
import "./routes/index.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

@service(#{ title: "JUDU Android client API (observed)" })
@info(#{ version: "1.10.0" })
@server(
  "https://core.judu.lt",
  "Production API configured for the JUDU 1.10.0 Android client."
)
@doc("""
  Unofficial, evidence-backed description of the HTTP behavior of the JUDU 1.10.0
  Android client (package com.judu, versionCode 148). It is not a server-complete
  contract.

  Evidence is static: Dart AOT string literals and Blutter disassembly from the
  shipped libapp.so, plus bounded unauthenticated runtime probes (OPTIONS/GET/POST
  with empty bodies) used only to confirm route existence and allowed methods.
  Authenticated responses and server-side validation are not established.

  See AGENTS.md, EVIDENCE.md and evidence/endpoints.json for provenance and scope.
  """)
namespace Judu;

@doc("JWT bearer token issued by the application login flow.")
model JuduBearerAuth is BearerAuth;
