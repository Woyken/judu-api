using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/add-fcm-token")
@post
@tag("User")
@summary("Register a Firebase Cloud Messaging token")
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiAddFcmToken", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST; POST empty body -> 400 Invalid data (no auth challenge observed)"})
@doc("Request and response shapes are not established by the current evidence.")
op AddFcmToken(@body body?: unknown): UnresolvedResponse;

@route("/api/app-updated-user-data")
@patch
@tag("User")
@summary("Update the current user profile")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiUpdateUserData", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: PATCH; PATCH empty body -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op UpdateUserData(@body body?: unknown): UnresolvedResponse;

@route("/api/user-car/user-vehicles")
@get
@tag("User")
@summary("List the current user's saved vehicles")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiGetUserVehicles", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: GET; GET -> 302 redirect without a session"})
@doc("Request and response shapes are not established by the current evidence.")
op ListUserVehicles(): UnresolvedResponse;

@route("/api/user-car/create-from-app")
@post
@tag("User")
@summary("Create a saved vehicle")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiCreateUserVehicle", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op CreateUserVehicle(@body body?: unknown): UnresolvedResponse;

@route("/api/user-car/remove")
@delete
@tag("User")
@summary("Remove a saved vehicle")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiRemoveUserVehicle", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: DELETE"})
@doc("Request and response shapes are not established by the current evidence.")
op RemoveUserVehicle(@body body?: unknown): UnresolvedResponse;

@route("/api/mtis-user-data")
@post
@tag("User")
@summary("Fetch MTIS account linkage data for the current user")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiGetMtisUserData", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST; POST empty body -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op GetMtisUserData(@body body?: unknown): UnresolvedResponse;

