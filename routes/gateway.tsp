using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/app-curl-gateway")
@post
@tag("Gateway")
@summary("Proxy a partner API request through the application gateway")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/api_actions.dart",
    symbol: "makeGatewayRequest",
    addr: "0x6feb60",
    evidence: "Body keys url/body/method/authenticated at 0x6febbc-0x6fec00; OPTIONS -> 405 Allow: POST, GET, PUT, PATCH; POST empty body -> 401",
  }
)
@doc("""
  The body carries a partner target path plus its method and JSON-encoded body.
  The gateway forwards the request; the target itself is not an OpenAPI path on
  core.judu.lt. The reply is decoded per target by the caller, so only an open
  JSON object is described here. See evidence/gateway-operations.json and
  GATEWAY.md.
  """)
op AppCurlGateway(@body body?: AppCurlGatewayRequest): GatewayResponse;
