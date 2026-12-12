using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/disabled-parking")
@get
@tag("Mobility")
@summary("Fetch disabled-person parking locations")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_getDisabledParking",
    addr: "0x9ac094",
    evidence: "GET /api/disabled-parking; OPTIONS -> 405 Allow: GET; GET -> 401",
  }
)
@doc("The response is a list decoded element-wise by DisabledPersonParking.fromJson.")
op GetDisabledParking(): DisabledPersonParking[];

@route("/api/shelters")
@get
@tag("Mobility")
@summary("Fetch public transport shelters")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_getShelters",
    addr: "0x9721d8",
    evidence: "GET /api/shelters; OPTIONS -> 405 Allow: GET; GET -> 401",
  }
)
@doc("The response is a list decoded element-wise by Shelter.fromJson.")
op ListShelters(): Shelter[];

@route("/api-algo/park-and-ride")
@get
@tag("Mobility")
@summary("Fetch park-and-ride lots")
@useAuth(JuduBearerAuth)
@extension("x-host", "http://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/logic/providers/park_and_ride_lots_provider.dart",
    symbol: "fetchLots",
    addr: "0xbbac1c",
    evidence: "Uri.http('core.judu.lt','/api-algo/park-and-ride') then Dio.getUri; OPTIONS -> 405 Allow: GET; GET -> 401",
  }
)
@doc("The client uses plain HTTP for this call. The response is a list decoded element-wise by ParkAndRideLot.fromJson.")
op GetParkAndRide(): ParkAndRideLot[];

@route("/api-algo/search-route")
@post
@tag("Mobility")
@summary("Plan a public transport route")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_apiSearchRoute",
    addr: "0x6d8a48",
    evidence: "Body keys at route_planner_repository 0x6d7b0c-0x6d7d4c; OPTIONS -> 405 Allow: POST; POST empty body -> 401",
  }
)
@doc("Request body contains the origin, destination, departure flag, ISO-8601 departure time and route mode. The response is a list of RouteSegment values.")
op SearchRoute(@body body?: SearchRouteRequest): RouteSegment[];

@route("/api-algo/stop-board")
@post
@tag("Mobility")
@summary("Fetch the departure board for a stop")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_getStopDepartures",
    addr: "0x6e98d8",
    evidence: "Body keys stop/minutes/limit at dashboard_provider 0x6e96f4-0x6e973c; OPTIONS -> 405 Allow: POST",
  }
)
@doc("Request body contains the stop id, the look-ahead minutes and a result limit. The response is decoded by StopDashboardResponse.fromJson.")
op GetStopBoard(@body body?: StopBoardRequest): StopDashboardResponse;

@route("/api-algo/bike-lockers")
@get
@tag("Mobility")
@summary("Fetch bike locker locations")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_getBikeLockers",
    addr: "0x9aa80c",
    evidence: "GET /api-algo/bike-lockers; OPTIONS -> 405 Allow: GET; GET -> 401",
  }
)
@doc("The response is a list decoded element-wise by BikeLocker.fromJson.")
op GetBikeLockers(): BikeLocker[];

@route("/api-algo/search-address")
@post
@tag("Mobility")
@summary("Search addresses by text")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_apiSearchArcGisAddress",
    addr: "0xa7531c",
    evidence: "Body keys search/limit/language at route_planner_repository 0xa75164-0xa7518c; OPTIONS -> 405 Allow: POST",
  }
)
@doc("Request body contains the search text, a result limit and a language code. The response is a list of AddressSearchResult values.")
op SearchAddress(@body body?: AddressSearchRequest): AddressSearchResult[];

@route("/api-algo/get-stops")
@post
@tag("Mobility")
@summary("Fetch bus stops near a location")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_getStops",
    addr: "0xbcbbe8",
    evidence: "Empty data map passed to POST /api-algo/get-stops; OPTIONS -> 405 Allow: POST; POST empty body -> 401",
  }
)
@doc("The client sends an empty JSON object as the request body. The response is a list decoded element-wise by BusStop.fromMap.")
op GetBusStops(@body body?: EmptyRequest): BusStop[];

@route("/api-algo/get-bus-list")
@post
@tag("Mobility")
@summary("Fetch the list of buses for a stop")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/pal_api.dart",
    symbol: "_getBuses",
    addr: "0xbcc440",
    evidence: "Empty data map passed to POST /api-algo/get-bus-list; OPTIONS -> 405 Allow: POST",
  }
)
@doc("The client sends an empty JSON object as the request body. The response list is grouped by each item's type field; the cached items are decoded by Bus.fromMap.")
op GetBusList(@body body?: EmptyRequest): Bus[];

@route("/api-algo/get-routes")
@post
@tag("Mobility")
@summary("Fetch available transport routes")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "apiGetRoutes",
    addr: "0x718738",
    evidence: "Body key routes at 0x718774, list of GetRoutesRequest.toJson; OPTIONS -> 405 Allow: POST; POST empty body -> 401",
  }
)
@doc("Request body wraps a list of bus/side/type route descriptors under the key routes. The response is a list decoded element-wise by GetRoutesResponse.fromJson.")
op GetRoutes(@body body?: GetRoutesBody): GetRoutesResponse[];

@route("/api-algo/get-single-route")
@post
@tag("Mobility")
@summary("Fetch a single transport route")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "apiGetSingleRoute",
    addr: "0x9876fc",
    evidence: "Body keys bus/side/type/lat/lng at 0x987740-0x98778c; OPTIONS -> 405 Allow: POST",
  }
)
@doc("Request body contains the route descriptors and a coordinate. The response is an object whose route key is read at 0x9872c8.")
op GetSingleRoute(@body body?: GetSingleRouteRequest): SingleRouteResponse;

@route("/api-algo/stop-schedule")
@post
@tag("Mobility")
@summary("Fetch a stop timetable")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "apiGetStopBusScheduleByDay",
    addr: "0x987e24",
    evidence: "Body keys bus/stop/type/day at 0x987e6c-0x987eb8; OPTIONS -> 405 Allow: POST",
  }
)
@doc("Request body contains the bus, stop, type and day selectors. The response is a list decoded element-wise by ScheduleItem.fromJson.")
op GetStopSchedule(@body body?: GetStopScheduleRequest): ScheduleItem[];

@route("/api-algo/trip-schedule")
@post
@tag("Mobility")
@summary("Fetch a trip timetable")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "apiGetTripSchedule",
    addr: "0x9887f8",
    evidence: "Body keys tripId/serviceDate at 0x988834/0x988848; OPTIONS -> 405 Allow: POST",
  }
)
@doc("Request body contains the trip id and service date. The response object carries a stops list decoded element-wise by TripScheduleItem.fromJson.")
op GetTripSchedule(@body body?: GetTripScheduleRequest): TripScheduleResponse;

@route("/api-algo/get-location-address")
@post
@tag("Mobility")
@summary("Reverse-geocode a coordinate to an address")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://core.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "apiGetClosestAdressByCoordinates",
    addr: "0xa45bb4",
    evidence: "Body keys lat/lng/language at 0xa45bf0-0xa45c70; OPTIONS -> 405 Allow: POST",
  }
)
@doc("Request body contains a coordinate and language code. The decoded body is a String address cast at 0xa45cdc.")
op GetLocationAddress(@body body?: GetLocationAddressRequest): {
  @header contentType: "*/*";
  @body body: LocationAddressResponse;
};
