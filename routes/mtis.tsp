using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/partner/user/PhoneNumberDetect")
@get
@tag("User")
@summary("Detect the current user's phone number via MTIS")
@extension("x-host", "http://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/api_actions.dart",
    symbol: "apiDetectNumber",
    addr: "0x990660",
    evidence: "Uri.http('mtis2.m-transportas.lt','api/partner/user/PhoneNumberDetect') at 0x990694; authenticated Dio getUri at 0x9906bc; response key mobileToken at 0x990714; GET -> 400 userPhoneDetectFailed",
  }
)
@doc("""
  This call uses plain HTTP. The client sends it on the authenticated Dio
  instance, so it attaches `Authorization: Bearer <token>` when a token is stored,
  but an unauthenticated GET returned 400 userPhoneDetectFailed rather than 401.
  The server-side authentication requirement is therefore not proven and no
  @useAuth is claimed for this operation.
  """)
op DetectPhoneNumber(): PhoneDetectResponse;

@route("/api/judu/user/config")
@post
@tag("User")
@summary("Fetch MTIS user configuration")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "getUserConfig",
    addr: "0xa39cc8",
    evidence: "Body keys deviceId/locale at 0xa39d00/0xa39d44; POST empty body -> 401",
  }
)
@doc("Request body contains the device id and locale.")
op GetUserConfig(@body body?: UserConfigRequest): UserConfig;

@route("/api/judu/user/legacy-email")
@post
@tag("User")
@summary("Look up legacy e-mail linkage status")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "getEmailLinkageStatus",
    addr: "0xa69e3c",
    evidence: "Body key email at 0xa69eac; POST empty body -> 401",
  }
)
@doc("Request body contains the e-mail address to look up. The response is decoded by EmailLinkageStatus.fromJson.")
op GetEmailLinkage(@body body?: EmailLinkageRequest): EmailLinkageStatus;

@route("/api/judu/user/legacy-email/confirm")
@post
@tag("User")
@summary("Confirm a legacy e-mail PIN")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "confirmEmailPin",
    addr: "0xa6b028",
    evidence: "Body keys email/pin at 0xa6b09c/0xa6b0b0; POST empty body -> 401",
  }
)
@doc("Request body contains the e-mail address and PIN. The response is decoded by EmailLinkageStatus.fromJson.")
op ConfirmEmailPin(@body body?: ConfirmEmailPinRequest): EmailLinkageStatus;

@route("/api/judu/user/SendPin")
@post
@tag("User")
@summary("Send a phone-number verification PIN")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "sendPhoneVerificationPin",
    addr: "0xa69910",
    evidence: "Body keys phoneNumberToConfirm/phoneNumberType with constant 'ParkRide' at 0xa6993c-0xa6995c; POST empty body -> 401",
  }
)
@doc("Request body contains the phone number to confirm and the constant phoneNumberType 'ParkRide'. The awaited response body is not read.")
op SendPhonePin(@body body?: SendPhonePinRequest): IgnoredResponse;

@route("/api/judu/user/ConfirmPin")
@post
@tag("User")
@summary("Confirm a phone-number verification PIN")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "confirmPhoneVerificationPin",
    addr: "0xa6ab24",
    evidence: "Body keys phoneNumber/phoneNumberType/pin at 0xa6ab58-0xa6ab84; POST empty body -> 401",
  }
)
@doc("Request body contains the phone number, the constant phoneNumberType 'ParkRide' and the PIN. The awaited response body is not read.")
op ConfirmPhonePin(@body body?: ConfirmPhonePinRequest): IgnoredResponse;

@route("/api/judu/user/phone-numbers/deactivate")
@post
@tag("User")
@summary("Deactivate a linked phone number")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "removePhoneNumber",
    addr: "0xa60d64",
    evidence: "Body key id at 0xa60d94; POST empty body -> 401",
  }
)
@doc("Request body contains the numeric phone-number id.")
op DeactivatePhoneNumber(
  @body body?: DeactivatePhoneNumberRequest,
): IgnoredResponse;

@route("/api/judu/user/feedback")
@post
@tag("User")
@summary("Submit in-app user feedback")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/logic/providers/feedback_provider.dart",
    symbol: "submit",
    addr: "0xa60008",
    evidence: "Body keys score/feedback/service/appversion/acceptance at 0xa60068-0xa60208; POST empty body -> 401",
  }
)
@doc("Request body contains a numeric score, free-text feedback, service name, app version string and an acceptance value.")
op SubmitFeedback(@body body?: SubmitFeedbackRequest): IgnoredResponse;

@route("/api/judu/parking/fare")
@post
@tag("Mobility")
@summary("Fetch the parking fare for a zone and vehicle")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "getParkingFareInfo",
    addr: "0xa645e4",
    evidence: "Body keys zoneId/autoNumber/vehicleTypeId at 0xa64628-0xa64664; POST empty body -> 401",
  }
)
@doc("Request body contains a zone id, the vehicle plate and a vehicle type id. The response is decoded by ParkingFareInfo.fromJson.")
op GetParkingFare(@body body?: ParkingFareRequest): ParkingFareInfo;
