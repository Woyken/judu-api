using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@doc("Response envelope observed from unauthenticated requests. Presence in other responses is not established.")
model ApiError {
  @doc("HTTP-like status code returned in the JSON body by the Laravel backend.")
  code?: integer;

  @doc("Human-readable error message.")
  message?: string;
}

@doc("An HTTP response whose status, media type and body were not established by the available evidence.")
@defaultResponse
model UnresolvedResponse {
  @header contentType: "*/*";
  @body body: unknown;
}
