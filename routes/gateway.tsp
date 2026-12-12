using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/app-curl-gateway")
@post
@tag("Gateway")
@summary("Proxy a partner API request through the application gateway")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/mtis_api_gateway.dart", symbol: "_makeGatewayRequest", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST, GET, PUT, PATCH; POST empty body -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op AppCurlGateway(@body body?: unknown): UnresolvedResponse;

