using TypeSpec.Http;

namespace Judu;

@doc("Response fields read by Token.fromJson after login or token refresh.")
model TokenResponse {
  token?: string;
  refresh_token?: string;
}

@doc("Response field read by LicensePlatesProvider after listing saved vehicles.")
model UserVehiclesResponse {
  vehicles?: UserVehicle[];
}

@doc("One element of UserVehiclesResponse.vehicles, read by LicensePlatesProvider at 0xba7b88-0xba7c4c.")
model UserVehicle {
  id?: integer;
  isActive?: boolean;

  @doc("Stored without a wire type check; the client compares it to integer values at 0xba9494.")
  mtisVehicleTypeId?: integer;

  numberPlate?: string;
  type?: string;
  isRegitraVerified?: boolean;
}

@doc("Response fields read by JuduNotification.fromJson.")
model JuduNotification {
  imageUrl?: string;
  clickUrl?: string;
  dateTime?: string;
  title?: string;
  body?: string;
}

@doc("Response field read by NotificationsResponse.fromJson.")
model NotificationsResponse {
  notifications?: JuduNotification[];
}

@doc("Response field read by api_actions.apiDetectNumber.")
model PhoneDetectResponse {
  mobileToken?: string;
}

@doc("Response read by User.fromJson. Identity fields are read from the top-level map and legal/natural details from its nested user object.")
model User {
  user?: UserDetails;
  id?: integer;
  type?: string;
  name?: string;
  email?: string;
  firstName?: string;
  lastName?: string;
  address?: string;
  companyCode?: string;
  companyName?: string;
  vatCode?: string;
  country?: string;
  city?: string;
  phoneCountryCode?: string;
  phoneNumber?: string;
  selfEmployedCertificateNumber?: string;
  mtis_user_id?: string;
  fcmToken?: string;
  gtfsVersion?: string;
  legacyPhoneNumber?: string;
  hasLegacyUserId?: boolean;
  newsletter1?: boolean;
  personalizedAds?: boolean;
  bankCards?: BankCard[];
  banks?: Bank[];
  mobile?: string;
  mobileRevalidateRequired?: boolean;
  ticketPaymentTypes?: PaymentTypeSelection[];
  parkingPaymentTypes?: PaymentTypeSelection[];
  termsAndConditionsVersion?: integer;
  oldUserAccountIsMerged?: boolean;
}

@doc("Keys read from User.user after the legal/natural split at 0xa3b134.")
model UserDetails {
  legal?: boolean;
  legalName?: string;
  registryNumber?: string;
  country?: string;
  city?: string;
  address?: string;
  vatCode?: string;
  selfEmployedCertificateNumber?: string;
  phoneNumber?: string;
  legacyPhoneNumber?: string;
  hasLegacyUserId?: boolean;
  newsletter1?: boolean;
  personalizedAds?: boolean;
  vatNumber?: string;
  locale?: string;
  emailConfirmed?: boolean;
  phoneNumberConfirmed?: boolean;
}

@doc("Response read by EmailLinkageStatus.fromJson for the legacy e-mail lookup and confirmation.")
model EmailLinkageStatus {
  requiresConfirmation?: boolean;
  oldAccountMtisUserId?: integer;
  mticketLegacy?: boolean;
  mparkingLegacy?: boolean;
}

@doc("Element of the disabled-person parking list, read by DisabledPersonParking.fromJson.")
model DisabledPersonParking {
  adresas?: string;
  tipas?: string;
  vietu_skaicius?: float64;
  lat?: float64;
  lon?: float64;
}

@doc("Element of the shelter list, read by Shelter.fromJson.")
model Shelter {
  adresas?: string;
  pavadinimas?: string;
  talpa?: float64;
  pritaikyta_neigaliesiems?: boolean;
  lat?: float64;
  lon?: float64;
}

@doc("Element of the park-and-ride list, read by ParkAndRideLot.fromJson.")
model ParkAndRideLot {
  id?: integer;
  name?: string;
  address?: string;
  lat?: float64;
  lng?: float64;
  capacity?: integer;
  price?: integer;
  workingHours?: string;
  description?: string;
  instructions?: string;
  note?: string;
}

@doc("A route planner segment, read by RouteSegment.fromJson.")
model RouteSegment {
  arrival?: string;
  departure?: string;
  duration?: integer;
  instructions?: RouteInstruction[];
  polylines?: RoutePolyline[];
  route_type?: string;
  route_name?: string;
  distance?: integer;
  infrastructure?: BikeInfrastructure;
  infrastructure_segments?: BikeInfrastructureSegment[];
  _is_preferred_operator?: boolean;
}

@doc("Bike-infrastructure summary read by BikeInfrastructure.fromJson at 0x6e7120.")
model BikeInfrastructure {
  total_distance?: integer;
  bike?: BikeInfrastructureSummary;
  stairs?: BikeInfrastructureSummary;
  other?: BikeInfrastructureSummary;
}

@doc("Bike share of a route, read by BikeInfrastructureSummary.fromJson at 0x6e722c.")
model BikeInfrastructureSummary {
  distance?: integer;
  percent?: integer;
}

@doc("One encoded bike-infrastructure segment, read by BikeInfrastructureSegment.fromJson at 0x6e7328.")
model BikeInfrastructureSegment {
  encoded?: string;
  category?: string;
  type?: string;
  name?: string;
  surface?: string;
  surface_type?: string;
  color?: string;
  distance?: integer;
}

@doc("One step of a RouteSegment, read by Instruction.fromJson.")
model RouteInstruction {
  duration?: integer;
  travel_mode?: string;
  distance?: integer;
  last?: boolean;
  route_id?: string;
  departure_stop_id?: string;
  arrival_stop_id?: string;
  departure_time?: string;
  arrival_time?: string;
  headsign?: string;
  intermediate_stops?: RouteIntermediateStop[];
  side?: string;
  stop?: Record<unknown>;
}

@doc("One intermediate stop of a RouteInstruction, read by IntermediateStop.fromJson.")
model RouteIntermediateStop {
  id?: string;
}

@doc("One encoded polyline of a RouteSegment, read by ApiPolyline.fromJson.")
model RoutePolyline {
  encoded?: string;
  color?: string;
  shape?: string;
  dotted?: boolean;
}

@doc("Response of the stop departure board, read by StopDashboardResponse.fromJson.")
model StopDashboardResponse {
  stopId?: string;
  stopName?: string;
  generatedAt?: string;
  minutes?: integer;
  departures?: StopDeparture[];
}

@doc("One departure row, read by StopDeparture.fromJson.")
model StopDeparture {
  route?: string;
  type?: string;
  side?: string;
  direction?: string;
  scheduledDeparture?: string;
  secondsUntilDeparture?: integer;
  delayMinutes?: integer;
  realtime?: boolean;
  alerts?: Record<unknown>[];
  realtimeState?: string;

  @doc("Status token compared against scheduled/on_time/delayed/early/canceled at 0x6e9f34-0x6e9fcc.")
  status?: string;

  tripId?: string;
}

@doc("Element of the bike locker list, read by BikeLocker.fromJson.")
model BikeLocker {
  locker_number?: integer;
  locker_name?: string;
  latitude?: float64;
  longitude?: float64;
}

@doc("Element of the address search result list, read by AddressSearchResult.fromJson.")
model AddressSearchResult {
  id?: integer;
  placeId?: string;
  title?: string;
  subtitle?: string;

  @doc("Latitude string parsed with double.parse by the caller at 0xa75854.")
  lat?: string;

  @doc("Longitude string parsed with double.parse by the caller at 0xa75868.")
  lng?: string;

  type?: string;
}

@doc("One stop of the get-stops response, read by BusStop.fromMap.")
model BusStop {
  stopId?: integer;
  extId?: string;
  title?: string;

  @doc("BusStop.fromMap calls toString() and then double.parse, so the wire value may be a number or numeric string.")
  lat?: float64 | string;

  @doc("BusStop.fromMap calls toString() and then double.parse, so the wire value may be a number or numeric string.")
  lng?: float64 | string;

  direction?: string;
  buses?: Record<StopBus>;
}

@doc("One bus serving a BusStop, read by StopBus.fromMap.")
model StopBus {
  bus?: string;
  type?: string;
}

@doc("One bus of the get-bus-list response, read by Bus.fromMap after the client caches the raw list.")
model Bus {
  id?: string;
  bus?: string;
  title?: string;
  color?: string;
  type?: string;
  sides?: BusRouteSide[];
}

@doc("One side of a Bus, read by BusRouteSide.fromMap.")
model BusRouteSide {
  side?: string;
  name?: string;
}

@doc("One route of the get-routes response, read by GetRoutesResponse.fromJson.")
model GetRoutesResponse {
  bus?: string;
  side?: string;
  type?: string;
  shape_encoded?: string;
}

@doc("Response read by SingleRouteProvider.loadRoute. The client reads route and the top-level positions list.")
model SingleRouteResponse {
  route?: SingleRouteDetails;

  @doc("Top-level positions list; elements are cast to Map but their keys are not read.")
  positions?: Record<unknown>[];
}

@doc("Keys read from SingleRouteResponse.route at 0x9872c8-0x987388.")
model SingleRouteDetails {
  id?: integer;
  routeId?: string;
  bus?: string;
  title?: string;
  directionName?: string;
  color?: string;
  type?: string;
  side?: string;
  shape?: RouteShapePoint[];
  stops?: SingleRouteStop[];
  feedVersionId?: string;
  shape_encoded?: string;
}

@doc("One point of SingleRouteDetails.shape; lat/lng are wire strings.")
model RouteShapePoint {
  lat?: string;
  lng?: string;
}

@doc("One stop entry of SingleRouteDetails.stops. The client reads id with a String check and parses it to int at 0x9879ac-0x987a04.")
model SingleRouteStop {
  id?: string;
  lat?: string;
  lng?: string;
  name?: string;
  direction?: string;
}

@doc("One stop-schedule row, read by ScheduleItem.fromJson.")
model ScheduleItem {
  departure?: string;
  tripId?: string;
  direction?: string;
  serviceDate?: string;
  scheduledDeparture?: string;
  realtime?: boolean;
  status?: string;
  side?: string;
}

@doc("Trip-schedule wrapper; the client reads the stops list from the response body.")
model TripScheduleResponse {
  tripId?: string;
  serviceDate?: string;
  direction?: string;
  tripShortName?: string | null;
  directionId?: integer;
  route?: TripRoute;
  stops?: TripScheduleStop[];
}

@doc("Route descriptor nested under TripScheduleResponse.")
model TripRoute {
  routeId?: string;
  shortName?: string;
  longName?: string;
}

@doc("One stop row of TripScheduleResponse.stops.")
model TripScheduleStop {
  position?: integer;
  stopId?: string;
  stopCode?: string | null;
  name?: string;
  lat?: float64;
  lng?: float64;
  platformCode?: string | null;
  headsign?: string;
  arrival?: string;
  departure?: string;
  scheduledArrival?: string;
  scheduledDeparture?: string;
  arrivalDateTime?: string;
  departureDateTime?: string;
  arrivalDelayMinutes?: integer | null;
  departureDelayMinutes?: integer | null;
  realtime?: boolean;
  realtimeState?: string;
  status?: string;
  pickupAllowed?: boolean;
  dropoffAllowed?: boolean;
  selected?: boolean;
  passed?: boolean;
  minutesUntilDeparture?: integer | null;
}

@doc("Response of the reverse-geocoding call. The client casts the decoded body to String at 0xa45cdc.")
scalar LocationAddressResponse extends string;

@doc("Response read by UserConfig.fromJson.")
model UserConfig {
  bankCards?: BankCard[];
  banks?: Bank[];
  mobile?: string;
  mobileRevalidateRequired?: boolean;
  phoneNumber?: string;
  ticketPaymentTypes?: PaymentTypeSelection[];
  parkingPaymentTypes?: PaymentTypeSelection[];
  user?: UserAccount;
  phoneNumbers?: PhoneNumberModel[];
  serviceSettings?: ServiceSettings;
}

@doc("Account object nested under UserConfig.user and related account payloads.")
model UserAccount {
  userId?: integer;
  email?: string;
  phoneNumber?: string;
  firstName?: string;
  lastName?: string;
  legal?: boolean;
  legalName?: string;
  registryNumber?: string;
  vatNumber?: string;
  address?: string;
  city?: string;
  country?: string;
  selfEmployedCertificateNumber?: string;
  locale?: string;
  hasLegacyUserId?: boolean;
  legacyPhoneNumber?: string;
  newsletter1?: boolean;
  personalizedAds?: boolean;
}

@doc("Bank card entry read from account/config responses.")
model BankCard {
  id?: integer;
  cardName?: string;
  expiryDate?: string;
  pan?: string;
  scheme?: string;
  paymentTypeId?: integer;
}

@doc("Bank entry read from account/config responses.")
model Bank {
  id?: integer;
  name?: string;
  logoUrl?: string;
  description?: string;
  selected?: boolean;
  paymentTypeId?: integer;
}

@doc("Selected payment-type entry read from account/config responses.")
model PaymentTypeSelection {
  paymentTypeId?: integer;
  selected?: boolean;
  selectedId?: integer | null;
}

@doc("One phone number of UserConfig.phoneNumbers, read by PhoneNumberModel.fromJson.")
model PhoneNumberModel {
  @doc("Read as num at 0xa3a130 and converted to int at 0xa3a15c.")
  id?: float64;

  phoneNumber?: string;

  @doc("PhoneNumberType.fromJson compares both a string field and an integer field, so the wire value may be either.")
  phoneNumberType?: string | integer;
}

@doc("Keys read from UserConfig.serviceSettings at 0xa3a010.")
model ServiceSettings {
  @doc("Wire value compared to Smi 1 at 0xa3a040; the client stores the derived boolean locally.")
  boatSeasonClosed?: integer;
}

@doc("Parking fare quote returned by api/judu/parking/fare.")
model ParkingFareInfo {
  zoneId?: integer;
  accountingIntervalMinutes?: integer;
  minimumParkingMinutes?: integer;
  autoNumber?: string;
  vehicleTypeId?: integer;
  fareStructure?: ParkingFareStructure;
}

@doc("Fare structure nested under ParkingFareInfo.")
model ParkingFareStructure {
  type?: integer;
  fares?: ParkingFare[];
}

@doc("One fare row of ParkingFareStructure.fares.")
model ParkingFare {
  durationMinutes?: integer | null;
  ratePerInterval?: float64;
  pricePerHour?: float64;
}

@doc("Company registry record read by CompanyData.fromXml. All values are XML element text.")
model CompanyData {
  country?: string;
  code?: string;
  title?: string;
  address?: string;
  postCode?: string;
  email?: string;
  pvmCode?: string;
  mobile?: string;
  city?: string;
  street?: string;
  houseNo?: string;
}

@doc("Mapbox GL style document fetched by StyleReader. Keys read by the vector-tile style/theme readers are modelled; further style internals stay open.")
model MapStyleDocument {
  version?: integer | string;
  name?: string;
  center?: float64[];
  zoom?: float64;
  modified?: string;
  sprite?: string;
  sources?: Record<unknown>;
  layers?: Record<unknown>[];
}

@doc("Body of the application gateway reply. Callers decode each proxied target's own shape, so only an open JSON object is established.")
model GatewayResponse is Record<unknown>;

@doc("Open body placeholder for operations whose response body the client never reads. Status and media type are not established.")
model IgnoredResponseBody is Record<unknown>;

@doc("Response used where the client awaits the call only for completion and does not read the body; status and media type are unknown.")
model IgnoredResponse {
  @header contentType: "*/*";
  @body body?: IgnoredResponseBody;
}

@doc("""
  Binary invoice response returned by the gateway invoice targets. Not used by a
  direct operation. The PDF media type is inferred from the client's save path,
  not from an observed server response header.
  """)
model PdfResponse {
  @header contentType?: "*/*";
  @body body?: bytes;
}
