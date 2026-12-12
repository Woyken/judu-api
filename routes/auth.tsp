using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/application-login")
@post
@tag("Authentication")
@summary("Log in with email and password")
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiLogin", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op ApplicationLogin(@body body?: unknown): UnresolvedResponse;

@route("/api/auth/google/mobile")
@post
@tag("Authentication")
@summary("Log in with a Google mobile credential")
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiGoogleLogin", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op GoogleMobileLogin(@body body?: unknown): UnresolvedResponse;

@route("/api/app-password-reset")
@post
@tag("Authentication")
@summary("Request a password reset verification code")
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiRequestPasswordReset", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op RequestPasswordReset(@body body?: unknown): UnresolvedResponse;

@route("/api/app-password-reset-check-code")
@post
@tag("Authentication")
@summary("Check a password reset verification code")
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiCheckResetCode", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op CheckPasswordResetCode(@body body?: unknown): UnresolvedResponse;

@route("/api/app-password-reset-verification")
@post
@tag("Authentication")
@summary("Set a new password after reset verification")
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiSetNewPassword", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op CompletePasswordReset(@body body?: unknown): UnresolvedResponse;

@route("/api/token/refresh")
@post
@tag("Authentication")
@summary("Refresh an expired access token")
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "refreshToken", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 401; POST empty body -> 401 Missing JWT Refresh Token"})
@doc("Request and response shapes are not established by the current evidence.")
op RefreshToken(@body body?: unknown): UnresolvedResponse;

