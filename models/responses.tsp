namespace Judu;

@doc("Response fields read by Token.fromJson after login or token refresh.")
model TokenResponse {
  token?: string;
  refresh_token?: string;
}

@doc("Response field read by LicensePlatesProvider after listing saved vehicles.")
model UserVehiclesResponse {
  vehicles?: unknown[];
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
