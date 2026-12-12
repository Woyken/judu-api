using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api/notifications/{fcmToken}")
@get
@tag("Notifications")
@summary("Fetch app notifications for an FCM token")
@useAuth(JuduBearerAuth)
@extension("x-host", "https://mtis2.m-transportas.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/api_actions.dart",
    symbol: "apiGetNotifications",
    addr: "0x99e250",
    evidence: "FirebaseMessaging.getToken() at 0x99e288 interpolated after 'api/notifications/' at 0x99e2a8; authenticated Dio getUri at 0x99e300; response key notifications read at 0x99e3b8; GET -> 401 on mtis2",
  }
)
@doc("The fcmToken path segment is the current Firebase Cloud Messaging token. The response notifications array is decoded element-wise by JuduNotification.fromJson.")
op GetNotifications(@path fcmToken: string):
  | NotificationsResponse
  | UnresolvedResponse;
