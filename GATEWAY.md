# Application gateway targets

`ApiClient` exposes two ways to call MTIS partner paths:

1. `package:judu/data/api/api_actions.dart :: makeGatewayRequest(url, body, method)`
   (0x6feb60) always posts to `https://core.judu.lt/api/app-curl-gateway` with the
   JSON body `{"url": ..., "body": ..., "method": ..., "authenticated": 2}`.
2. `package:judu/logic/data_models/requests/gateway_request.dart` models a
   `GatewayRequest` (`url`, `body`, `method`, `authenticated`) that
   `_AppApi._makeGatewayRequest` (0x990338) posts to the same endpoint.
   Repository callers set `authenticated` to `1`; observed methods are `GET`
   and `POST`.

The target path is host-relative. The gateway request does not encode a target
host, so server-side host resolution is not established. These targets are
therefore **not** OpenAPI paths on `core.judu.lt`; they are listed here and in
`evidence/gateway-operations.json` only.

Target ids live in the same namespace as OpenAPI operationIds, so a target that
would collide with a direct operation carries a `Partner` infix: the gateway
target `GetPartnerUserConfig` (`api/partner/user/config`) versus the direct
`GetUserConfig` (`api/judu/user/config` on mtis2). `scripts/check.mjs` rejects any
gateway target id that matches a catalogued operationId.

## Targets

| Id | Method | Target path | Caller | Request body |
| --- | --- | --- | --- | --- |
| ReactivateTicket | POST | `api/partner/ticket/single` | `mtis_api_gateway.gatewayReactivateTicket` 0x6fea60 | `{ticketId, deviceId}` |
| TicketsHistory | POST | `api/partner/ticket/history` | `gatewayTicketsHistory` 0x96fb94 | `{skip, take, sortExpression:"PayDoneTime DESC"}` |
| ParkingsHistory | POST | `api/partner/parking/history` | `gatewayParkingsHistory` 0x970a88 | `{skip, take, sortExpression:"startTime DESC"}` |
| GetPartnerUserConfig | POST | `api/partner/user/config` | `gatewayGetUserConfig` 0x98fae4 | `{deviceId, locale}` |
| GetTransferTicketsList | POST | `api/partner/ticket/transfer/TicketList` | `gatewayGetTransferTicketsList` 0x9a8b04 | empty string |
| StartParking | POST | `api/partner/parking` | `gatewayStartParking` 0xa64bd4 | caller body: `{autoNumber, vehicleTypeId, zoneId, paymentTypeId, cardId, autoStopTime, reminder}` |
| ActivateTicket | POST | `api/partner/ticket/activate` | `gatewayActivateTicket` 0xa655d0 | `{productId, deviceId}` |
| PurchaseTicket | POST | `api/partner/ticket/order` | `gatewayPurchaseTicket` 0xa66834 | `{items, paymentTypeId, cardId|banklinkId}` (built in `api_actions.purchaseTickets`) |
| AddBankCard | POST | `api/partner/bankCard/SetupDirect` | `gatewayAddBankCard` 0xa66be0 | `{ownerType:"individual", firstName, lastName, email, address:"Unknown"}` |
| SendPin | POST | `api/partner/user/SendPin` | `gatewaySendPin` 0xa6a11c | `{phoneNumberToConfirm, deviceId}` |
| ConfirmPin | POST | `api/partner/user/confirmPin` | `gatewayConfirmPin` 0xa6b1c8 | `{pin, phoneNumberToConfirm, deviceId}` |
| TransferTickets | POST | `api/partner/ticket/transfer` | `gatewayTransferTickets` 0xa78da8 | `{items:[{productId, quantity, receiverEmail}]}` (built in `api_actions.transferTickets`) |
| StopParking | POST | `api/partner/parking/{id}/stop` | `gatewayStopParking` 0xba277c | `{paymentTypeId, cardId, zoneId}` |
| GetActiveParkings | POST | `api/partner/parking/listall` | `gatewayGetActiveParkings` 0xba6c18 | empty string |
| UpdateFcmDevice | POST | `api/partner/device` | `updateMtisFCM` 0xbb7904 | `{serviceId:"JuduApp", providerKey, providerType:"FCM", deviceId}` |
| DeleteAccount | POST | `api/partner/user/gdpr_delete` | `gatewayDeleteAccount` 0xbd162c | empty string |
| RemoveBankCard | POST | `api/partner/bankCard/delete` | `gatewayRemoveBankCard` 0xbd246c | `{bankCardId}` |
| GetParkingPrice | POST | `api/partner/parking/price` | `gatewayGetParkingPrice` 0xbd9478 | `{id, OrderInitializationType}` |
| ParkingHistoryInvoice | POST | `api/partner/parking/invoice` | `gatewayParkingHistoryInvoice` 0xc26bbc | `{id}` (binary response) |
| TicketHistoryInvoice | POST | `api/partner/ticket/invoice` | `gatewayTicketHistoryInvoice` 0xc27640 | `{id}` (binary response) |
| VerifyPhoneNumberHHE | POST | `api/partner/user/PhoneNumber` | `mtis_repository.verifyPhoneNumberHHE` 0x98fef0 | `{mobileToken, deviceId}` |
| GetExpiredTickets | POST | `api/partner/ticket/expired` | `gatewayGetExpiredTickets` 0x991c48 | `{skip, take}` |
| GetTickets | POST | `api/partner/ticket` | `gatewayGetTickets` 0x99a04c | `{DeviceId}` |
| GetTicketProducts | GET | `api/partner/ticket/products` | `getUpdatedProductsAndDiscounts` 0x99bb30 | empty string |
| GetParkingConfig | GET | `api/partner/parking/config` | `api_actions.getUpdatedZonesData` 0xbbb8bc | empty string |
| GetMigrationResults | POST | `/api/partner/ticket/legacy` | `migration_repository.getMigrationResults` 0x9a7654 | empty string |
| UnlinkLegacyAccount | POST | `/api/partner/user/removelegacyaccount` | `migration_repository.unlinkAccount` 0xa387dc | empty string |

The two `migration_repository` rows are built with `GatewayRequest.toJson` and posted
directly through `Dio.post('/api/app-curl-gateway', ...)` on the authenticated
`ApiClient._dio`, with `authenticated: 1` and `HttpMethod` POST
(`Obj HttpMethod@e467d1`). They are also the only targets whose string literal keeps a
leading slash (`"/api/partner/..."`); the literal is recorded as observed.

## Exception: direct `api/partner/...` call

`api_actions.dart :: apiDetectNumber` (0x990660) calls
`Uri.http("mtis2.m-transportas.lt", "api/partner/user/PhoneNumberDetect")`
directly with `Dio.getUri`. It is **not** a gateway target and is catalogued as
the direct operation `DetectPhoneNumber`.

## Exception: direct `api/judu/...` calls

`algo_api.dart` passes `domain: "mtis2.m-transportas.lt"` to `_post` for every
`api/judu/...` call, so those calls are direct HTTPS requests to
`mtis2.m-transportas.lt` (or plain HTTP where noted). They are catalogued as
direct operations with `x-host`, not as gateway targets:

- `getUserConfig`, `removePhoneNumber`, `getParkingFareInfo`,
  `sendPhoneVerificationPin`, `getEmailLinkageStatus`,
  `confirmPhoneVerificationPin`, `confirmEmailPin`
- `feedback_provider.submit` calls `https://mtis2.m-transportas.lt/api/judu/user/feedback`

## Probe

Unauthenticated `OPTIONS /api/app-curl-gateway` returns
`405 Allow: POST, GET, PUT, PATCH`; an empty-body `POST` returns `401`.
