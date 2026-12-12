using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/application-login")
@post
@tag("Authentication")
@summary("Log in with email and password")
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_login",
    addr: "0xb6b224",
    evidence: "Body keys email/password built by auth_repository.login 0xb6b0f0/0xb6b104; _login sets request option extra {useAuth: false} at 0xb6b260, so no Authorization header is attached; OPTIONS -> 405 Allow: POST; POST empty body -> 400 Invalid data",
  }
)
@doc("Request body keys are built by auth_repository.login. Response fields token and refresh_token are read by Token.fromJson. The call explicitly opts out of the bearer header.")
op ApplicationLogin(@body body?: ApplicationLoginRequest):
  | TokenResponse
  | UnresolvedResponse;

@route("/api/auth/google/mobile")
@post
@tag("Authentication")
@summary("Log in with a Google mobile credential")
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/logic/repositories/auth_repository.dart",
    symbol: "loginWithGoogle",
    addr: "0xb6a6bc",
    evidence: "Body key id_token at 0xb6a774; response keys token/refresh_token read at 0xb6a81c/0xb6a87c; OPTIONS -> 405 Allow: POST",
  }
)
@doc("The client posts the Google id_token with the public Dio client and reads token and refresh_token from the response.")
op GoogleMobileLogin(@body body?: GoogleMobileLoginRequest):
  | TokenResponse
  | UnresolvedResponse;

@route("/api/app-password-reset")
@post
@tag("Authentication")
@summary("Request a password reset verification code")
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_apiRequestPasswordReset",
    addr: "0xbb35fc",
    evidence: "Body key email built at forgot_password_email_step 0xbb41f8 and forgot_password_code_step 0xbb34d8; sent on ApiClient._dio with no useAuth opt-out; OPTIONS -> 405 Allow: POST; POST empty body -> 400 Invalid request",
  }
)
@doc("""
  Request body contains the e-mail address entered in the forgot-password flow.
  The call runs on the authenticated Dio instance, which attaches a stored bearer
  token, but probes returned a validation error rather than an auth challenge, so
  no @useAuth is claimed.
  """)
op RequestPasswordReset(@body body?: PasswordResetRequest): UnresolvedResponse;

@route("/api/app-password-reset-check-code")
@post
@tag("Authentication")
@summary("Check a password reset verification code")
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_apiCheckResetCode",
    addr: "0xbb318c",
    evidence: "Body keys email/password_reset_code at 0xbb3038/0xbb305c; sent on ApiClient._dio with no useAuth opt-out; OPTIONS -> 405 Allow: POST; POST empty body -> 400 Invalid request",
  }
)
@doc("""
  Request body contains the e-mail address and the password reset code. The call
  runs on the authenticated Dio instance, which attaches a stored bearer token,
  but probes returned a validation error rather than an auth challenge, so no
  @useAuth is claimed.
  """)
op CheckPasswordResetCode(
  @body body?: PasswordResetCheckCodeRequest,
): UnresolvedResponse;

@route("/api/app-password-reset-verification")
@post
@tag("Authentication")
@summary("Set a new password after reset verification")
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_apiSetNewPassword",
    addr: "0xbb4d1c",
    evidence: "Body keys email/password_reset_code/new_password at 0xbb4bb8/0xbb4bdc/0xbb4bf4; sent on ApiClient._dio with no useAuth opt-out; OPTIONS -> 405 Allow: POST; POST empty body -> 400 Invalid request",
  }
)
@doc("""
  Request body contains the e-mail address, the reset code and the new password.
  The call runs on the authenticated Dio instance, which attaches a stored bearer
  token, but probes returned a validation error rather than an auth challenge, so
  no @useAuth is claimed.
  """)
op CompletePasswordReset(
  @body body?: PasswordResetVerificationRequest,
): UnresolvedResponse;

@route("/api/token/refresh")
@post
@tag("Authentication")
@summary("Refresh an expired access token")
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/logic/services/api_client.dart",
    symbol: "AuthInterceptor._performTokenRefresh",
    addr: "0xd23ba4",
    evidence: "Body key refresh_token at 0xd23bf8; OPTIONS -> 401; POST empty body -> 401 Missing JWT Refresh Token",
  }
)
@doc("The client posts the stored refresh token and decodes the response with Token.fromJson.")
op RefreshToken(@body body?: TokenRefreshRequest):
  | TokenResponse
  | UnresolvedResponse;

@route("/mtis-authorization")
@post
@tag("Authentication")
@summary("Create an MTIS-linked application account")
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_apiPalRegister",
    addr: "0xb6f388",
    evidence: "RegisterRequest.toJson keys 0xaec32c-0xaec478; sent on ApiClient._dio with no useAuth opt-out; OPTIONS -> 405 Allow: POST; POST empty body -> 400 userEmail is required",
  }
)
@doc("""
  Request body is RegisterRequest.toJson. The registration page constructs
  type='natural'. The call runs on the authenticated Dio instance, which attaches
  a stored bearer token, but probes returned a validation error rather than an auth
  challenge, so no @useAuth is claimed.
  """)
op RegisterMtisAuthorization(
  @body body?: RegisterMtisRequest,
): UnresolvedResponse;
