using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/add-fcm-token")
@post
@tag("User")
@summary("Register a Firebase Cloud Messaging token")
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_apiAddFcmToken",
    addr: "0xbb7b30",
    evidence: "Body key fcmToken built at push_notification_service 0xbb78a4; post goes through the authenticated _AppApi Dio; OPTIONS -> 405 Allow: POST; POST empty body -> 400 Invalid data",
  }
)
@doc("""
  Request body contains the current FCM token. The client uses its authenticated
  Dio instance, but an empty-body probe returned 400 rather than a 401 challenge,
  so the server-side auth requirement stays unknown and no @useAuth is claimed.
  """)
op AddFcmToken(@body body?: AddFcmTokenRequest): UnresolvedResponse;

@route("/api/app-updated-user-data")
@patch
@tag("User")
@summary("Update the current user profile")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_apiUpdateUserData",
    addr: "0xb9cffc",
    evidence: "UserUpdateRequest.toJson keys 0xaec694-0xaec7a8; OPTIONS -> 405 Allow: PATCH; PATCH empty body -> 401",
  }
)
@doc("Request body is UserUpdateRequest.toJson, built by the update-details and profile pages.")
op UpdateUserData(@body body?: UserUpdateRequest): UnresolvedResponse;

@route("/api/user-car/user-vehicles")
@get
@tag("User")
@summary("List the current user's saved vehicles")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_getUserVehicles",
    addr: "0xba92d8",
    evidence: "Response key vehicles read at license_plates_provider 0xba79b4; OPTIONS -> 405 Allow: GET; GET -> 302 redirect without a session",
  }
)
@doc("The response field vehicles is consumed by LicensePlatesProvider.")
op ListUserVehicles(): UserVehiclesResponse | UnresolvedResponse;

@route("/api/user-car/create-from-app")
@post
@tag("User")
@summary("Create a saved vehicle")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_addUserVehicle",
    addr: "0xba957c",
    evidence: "Body keys numberPlate/vehicleType at license_plates_provider 0xba7718/0xba7734; OPTIONS -> 405 Allow: POST",
  }
)
@doc("Request body contains the licence plate and vehicle type selected by the user.")
op CreateUserVehicle(@body body?: CreateUserVehicleRequest): UnresolvedResponse;

@route("/api/user-car/remove")
@delete
@tag("User")
@summary("Remove a saved vehicle")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_removeUserVehicle",
    addr: "0xbd2c3c",
    evidence: "Body key numberPlate at license_plates_provider 0xbd2a04; OPTIONS -> 405 Allow: DELETE",
  }
)
@doc("Request body contains the licence plate to remove.")
op RemoveUserVehicle(@body body?: RemoveUserVehicleRequest): UnresolvedResponse;

@route("/api/mtis-user-data")
@post
@tag("User")
@summary("Fetch MTIS account linkage data for the current user")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_getUserData",
    addr: "0xa3a518",
    evidence: "Body key DeviceId at mtis_repository.getUserData 0xa3a3cc; OPTIONS -> 405 Allow: POST; POST empty body -> 401",
  }
)
@doc("Request body contains DeviceId. The response is decoded by User.fromJson.")
op GetMtisUserData(@body body?: MtisUserDataRequest): UnresolvedResponse;
