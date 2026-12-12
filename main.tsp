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
  "Production application API configured for the JUDU 1.10.0 Android client."
)
@server(
  "https://mtis2.m-transportas.lt",
  "MTIS backend that also receives direct account and notification calls from the client."
)
@doc("""
  Unofficial, evidence-backed description of the HTTP behavior of the JUDU 1.10.0
  Android client (package com.judu, versionCode 148). It is not a server-complete
  contract.
  
  Paths are host-relative and the two @server entries only make the two primary
  hosts visible. The authoritative destination of every operation is its `x-host`
  extension, which also carries hosts that have no @server entry
  (`http://core.judu.lt`, `http://mtis2.m-transportas.lt`,
  `https://maps.judu.lt`, `https://rekvizitai.vz.lt`). Consumers must use `x-host`
  rather than the @server list to route a request.
  
  Evidence is static: Dart AOT string literals and Blutter disassembly from the
  shipped libapp.so, plus bounded unauthenticated runtime probes used to confirm
  route existence and allowed methods. Additional models were filled from
  authenticated read-only observations with the account owner's consent; no
  purchases, activation/transfer, parking sessions, profile changes or account
  mutations were performed. Authenticated response completeness and server-side
  validation are not established.
  
  Response schemas are partial client-read views, not complete server contracts.
  The 200 status emitted for typed response models is the compiler's default, not
  proof that the server always answers 200.
  
  See AGENTS.md, EVIDENCE.md and evidence/endpoints.json for provenance and scope.
  """)
namespace Judu;

@doc("JWT bearer token issued by the application login flow.")
model JuduBearerAuth is BearerAuth;
