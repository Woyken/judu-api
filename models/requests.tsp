using TypeSpec.Http;

namespace Judu;

@doc("Body map built by auth_repository.login and posted by _AppApi._login.")
model ApplicationLoginRequest {
  email?: string;
  password?: string;
}

@doc("Body map built by auth_repository.loginWithGoogle.")
model GoogleMobileLoginRequest {
  id_token?: string;
}

@doc("Body map built by the forgot-password flow.")
model PasswordResetRequest {
  email?: string;
}

@doc("Body map built by the password-reset code step.")
model PasswordResetCheckCodeRequest {
  email?: string;
  password_reset_code?: string;
}

@doc("Body map built by the password-reset password step.")
model PasswordResetVerificationRequest {
  email?: string;
  password_reset_code?: string;
  new_password?: string;
}

@doc("Body map built by AuthInterceptor._performTokenRefresh.")
model TokenRefreshRequest {
  refresh_token?: string;
}

@doc("RegisterRequest.toJson body posted to /mtis-authorization.")
model RegisterMtisRequest {
  type?: string;
  userEmail?: string;
  password?: string;
  firstName?: string;
  lastName?: string;
  companyCode?: string;
  companyName?: string;
  vatCode?: string;
  country?: string;
  city?: string;
  address?: string;
  selfEmploymentCertificateNumber?: string;
  mtisUserId?: string;
  newsletter1?: boolean;
  personalizedAds?: boolean;
}

@doc("Body map built by push_notification_service.")
model AddFcmTokenRequest {
  fcmToken?: string;
}

@doc("UserUpdateRequest.toJson body posted to the user profile endpoint.")
model UserUpdateRequest {
  firstName?: string;
  lastName?: string;
  phoneNumber?: string;
  companyCode?: string;
  companyName?: string;
  vatCode?: string;
  country?: string;
  city?: string;
  address?: string;
  selfEmploymentCertificateNumber?: string;
  newsletter1?: boolean;
  personalizedAds?: boolean;
}

@doc("Body map built by LicensePlatesProvider.addUserVehicle.")
model CreateUserVehicleRequest {
  numberPlate?: string;

  @doc("VehicleType enum selected on the plate form; serialized as a scalar string by the client.")
  vehicleType?: string;
}

@doc("Body map built by LicensePlatesProvider.removePlate.")
model RemoveUserVehicleRequest {
  numberPlate?: string;
}

@doc("Body map built by MtisRepository.getUserData.")
model MtisUserDataRequest {
  DeviceId?: string;
}

@doc("Body map built by RoutePlannerRepository before calling apiSearchRoute.")
model SearchRouteRequest {
  numItineraries?: integer;
  fromLat?: float64;
  fromLng?: float64;
  toLat?: float64;
  toLng?: float64;
  depart?: boolean;
  dateTime?: string;
  routeMode?: string;
}

@doc("Body map built by DashboardProvider before calling getStopDepartures.")
model StopBoardRequest {
  stop?: integer;
  minutes?: integer;
  limit?: integer;
}

@doc("Body map built by RoutePlannerRepository.searchLocations.")
model AddressSearchRequest {
  search?: string;
  limit?: integer;
  language?: string;
}

@doc("One element of the GetRoutesRequest list encoded into the get-routes body.")
model GetRoutesRequest {
  bus?: string;
  side?: string;
  type?: string;
}

@doc("Body map built by algo_api.apiGetRoutes.")
model GetRoutesBody {
  routes?: GetRoutesRequest[];
}

@doc("Body map built by algo_api.apiGetSingleRoute.")
model GetSingleRouteRequest {
  bus?: string;
  side?: string;
  type?: string;
  lat?: float64;
  lng?: float64;
}

@doc("Body map built by algo_api.apiGetStopBusScheduleByDay.")
model GetStopScheduleRequest {
  bus?: string;
  stop?: integer;
  type?: string;
  day?: string;
}

@doc("Body map built by algo_api.apiGetTripSchedule.")
model GetTripScheduleRequest {
  tripId?: string;
  serviceDate?: string;
}

@doc("Body map built by algo_api.apiGetClosestAdressByCoordinates.")
model GetLocationAddressRequest {
  lat?: float64;
  lng?: float64;
  language?: string;
}

@doc("Body of /api/app-curl-gateway as constructed by makeGatewayRequest and GatewayRequest.toJson.")
model AppCurlGatewayRequest {
  @doc("Gateway target path, for example api/partner/ticket.")
  url?: string;

  @doc("JSON-encoded string produced by the caller, or an empty string.")
  body?: string;

  @doc("HTTP method string selected by the caller.")
  method?: string;

  @doc("Observed value 2 for api_actions.makeGatewayRequest and 1 for repository-built GatewayRequest objects.")
  authenticated?: integer;
}

@doc("Body map built by algo_api.getUserConfig.")
model UserConfigRequest {
  deviceId?: string;
  locale?: string;
}

@doc("Body map built by algo_api.getParkingFareInfo.")
model ParkingFareRequest {
  zoneId?: integer;
  autoNumber?: string;
  vehicleTypeId?: integer;
}

@doc("Body map built by algo_api.removePhoneNumber.")
model DeactivatePhoneNumberRequest {
  id?: integer;
}

@doc("Body map built by algo_api.sendPhoneVerificationPin.")
model SendPhonePinRequest {
  phoneNumberToConfirm?: string;

  @doc("Constant 'ParkRide' observed in the client.")
  phoneNumberType?: string;
}

@doc("Body map built by algo_api.confirmPhoneVerificationPin.")
model ConfirmPhonePinRequest {
  phoneNumber?: string;

  @doc("Constant 'ParkRide' observed in the client.")
  phoneNumberType?: string;

  pin?: string;
}

@doc("Body map built by algo_api.getEmailLinkageStatus.")
model EmailLinkageRequest {
  email?: string;
}

@doc("Body map built by algo_api.confirmEmailPin.")
model ConfirmEmailPinRequest {
  email?: string;
  pin?: string;
}

@doc("Body map built by FeedbackProvider.submit.")
model SubmitFeedbackRequest {
  score?: integer;
  feedback?: string;
  service?: string;
  appversion?: string;

  @doc("Contact-consent value passed from FeedbackContactConsentBottomSheet and written into the map at 0xa60208.")
  acceptance?: boolean;
}

@doc("Empty JSON object explicitly supplied as the Dio data argument.")
model EmptyRequest {}
