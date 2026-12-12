using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/disabled-parking")
@get
@tag("Mobility")
@summary("Fetch disabled-person parking locations")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiGetDisabledParking", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: GET; GET -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op GetDisabledParking(): UnresolvedResponse;

@route("/api/shelters")
@get
@tag("Mobility")
@summary("Fetch public transport shelters")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/api_actions.dart", symbol: "apiGetShelters", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: GET; GET -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op ListShelters(): UnresolvedResponse;

@route("/api-algo/get-stops")
@post
@tag("Mobility")
@summary("Fetch bus stops near a location")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetStops", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST; POST empty body -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op GetBusStops(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/get-bus-list")
@post
@tag("Mobility")
@summary("Fetch the list of buses for a stop")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetBusList", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op GetBusList(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/bike-lockers")
@get
@tag("Mobility")
@summary("Fetch bike locker locations")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetBikeLockers", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: GET; GET -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op GetBikeLockers(): UnresolvedResponse;

@route("/api-algo/park-and-ride")
@get
@tag("Mobility")
@summary("Fetch park-and-ride lots")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetParkAndRide", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: GET; GET -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op GetParkAndRide(): UnresolvedResponse;

@route("/api-algo/search-address")
@post
@tag("Mobility")
@summary("Search addresses by text")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiSearchAddress", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op SearchAddress(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/search-route")
@post
@tag("Mobility")
@summary("Plan a public transport route")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiSearchRoute", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST; POST empty body -> 401"})
@doc("Request and response shapes are not established by the current evidence.")
op SearchRoute(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/stop-board")
@post
@tag("Mobility")
@summary("Fetch the departure board for a stop")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetStopBoard", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op GetStopBoard(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/get-location-address")
@post
@tag("Mobility")
@summary("Reverse-geocode a coordinate to an address")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetClosestAdressByCoordinates", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op GetLocationAddress(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/get-routes")
@post
@tag("Mobility")
@summary("Fetch available transport routes")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetRoutes", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op GetRoutes(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/get-single-route")
@post
@tag("Mobility")
@summary("Fetch a single transport route")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetSingleRoute", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op GetSingleRoute(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/stop-schedule")
@post
@tag("Mobility")
@summary("Fetch a stop timetable")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetStopBusScheduleByDay", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op GetStopSchedule(@body body?: unknown): UnresolvedResponse;

@route("/api-algo/trip-schedule")
@post
@tag("Mobility")
@summary("Fetch a trip timetable")
@useAuth(JuduBearerAuth)
@extension("x-source", #{file: "package:judu/data/api/algo_api.dart", symbol: "apiGetTripSchedule", evidence: "Path literal in libapp.so; runtime probe: OPTIONS -> 405 Allow: POST"})
@doc("Request and response shapes are not established by the current evidence.")
op GetTripSchedule(@body body?: unknown): UnresolvedResponse;

