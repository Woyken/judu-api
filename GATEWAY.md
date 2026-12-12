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
| ReactivateTicket | POST | `api/partner/ticket/single` | `mtis_api_gateway.gatewayReactivateTicket` 0x6fea60 | `{ticketId: integer, deviceId: string}` |
| TicketsHistory | POST | `api/partner/ticket/history` | `gatewayTicketsHistory` 0x96fb94 | `{skip: integer, take: integer, sortExpression: string("PayDoneTime DESC")}` |
| ParkingsHistory | POST | `api/partner/parking/history` | `gatewayParkingsHistory` 0x970a88 | `{skip: integer, take: integer, sortExpression: string("startTime DESC")}` |
| GetPartnerUserConfig | POST | `api/partner/user/config` | `gatewayGetUserConfig` 0x98fae4 | `{deviceId: string, locale: string}` |
| GetTransferTicketsList | POST | `api/partner/ticket/transfer/TicketList` | `gatewayGetTransferTicketsList` 0x9a8b04 | empty string |
| StartParking | POST | `api/partner/parking` | `gatewayStartParking` 0xa64bd4 | `{autoNumber: string, vehicleTypeId: integer, zoneId: integer, paymentTypeId: integer, cardId: integer, autoStopTime: string, reminder: boolean}` |
| ActivateTicket | POST | `api/partner/ticket/activate` | `gatewayActivateTicket` 0xa655d0 | `{productId: integer, deviceId: string}` |
| PurchaseTicket | POST | `api/partner/ticket/order` | `gatewayPurchaseTicket` 0xa66834 | `{items: array<{productId: integer, discountId: integer, amount: integer}>, paymentTypeId: integer, cardId: integer, banklinkId: integer}` |
| AddBankCard | POST | `api/partner/bankCard/SetupDirect` | `gatewayAddBankCard` 0xa66be0 | `{ownerType: string("individual"), firstName: string, lastName: string, email: string, address: string("Unknown")}` |
| SendPin | POST | `api/partner/user/SendPin` | `gatewaySendPin` 0xa6a11c | `{phoneNumberToConfirm: string, deviceId: string}` |
| ConfirmPin | POST | `api/partner/user/confirmPin` | `gatewayConfirmPin` 0xa6b1c8 | `{pin: string, phoneNumberToConfirm: string, deviceId: string}` |
| TransferTickets | POST | `api/partner/ticket/transfer` | `gatewayTransferTickets` 0xa78da8 | `{items: array<{productId: integer, quantity: integer, receiverEmail: string}>}` |
| StopParking | POST | `api/partner/parking/{id}/stop` | `gatewayStopParking` 0xba277c | `{paymentTypeId: integer, cardId: integer, zoneId: integer}` |
| GetActiveParkings | POST | `api/partner/parking/listall` | `gatewayGetActiveParkings` 0xba6c18 | empty string |
| UpdateFcmDevice | POST | `api/partner/device` | `updateMtisFCM` 0xbb7904 | `{serviceId: string("JuduApp"), providerKey: string, providerType: string("FCM"), deviceId: string}` |
| DeleteAccount | POST | `api/partner/user/gdpr_delete` | `gatewayDeleteAccount` 0xbd162c | empty string |
| RemoveBankCard | POST | `api/partner/bankCard/delete` | `gatewayRemoveBankCard` 0xbd246c | `{bankCardId: integer}` |
| GetParkingPrice | POST | `api/partner/parking/price` | `gatewayGetParkingPrice` 0xbd9478 | `{id: integer, OrderInitializationType: integer}` |
| ParkingHistoryInvoice | POST | `api/partner/parking/invoice` | `gatewayParkingHistoryInvoice` 0xc26bbc | `{id: integer}` (binary response; see `PdfResponse`) |
| TicketHistoryInvoice | POST | `api/partner/ticket/invoice` | `gatewayTicketHistoryInvoice` 0xc27640 | `{id: integer}` (binary response; see `PdfResponse`) |
| VerifyPhoneNumberHHE | POST | `api/partner/user/PhoneNumber` | `mtis_repository.verifyPhoneNumberHHE` 0x98fef0 | `{mobileToken: string, deviceId: string}` (response typed by `VerifyPhoneResponse`) |
| GetExpiredTickets | POST | `api/partner/ticket/expired` | `gatewayGetExpiredTickets` 0x991c48 | `{skip: integer, take: integer}` |
| GetTickets | POST | `api/partner/ticket` | `gatewayGetTickets` 0x99a04c | `{DeviceId: string}` |
| GetTicketProducts | GET | `api/partner/ticket/products` | `getUpdatedProductsAndDiscounts` 0x99bb30 | empty string |
| GetParkingConfig | GET | `api/partner/parking/config` | `api_actions.getUpdatedZonesData` 0xbbb8bc | empty string |
| GetMigrationResults | POST | `/api/partner/ticket/legacy` | `migration_repository.getMigrationResults` 0x9a7654 | empty string |
| UnlinkLegacyAccount | POST | `/api/partner/user/removelegacyaccount` | `migration_repository.unlinkAccount` 0xa387dc | empty string |

The two `migration_repository` rows are built with `GatewayRequest.toJson` and posted
directly through `Dio.post('/api/app-curl-gateway', ...)` on the authenticated
`ApiClient._dio`, with `authenticated: 1` and `HttpMethod` POST
(`Obj HttpMethod@e467d1`). They are also the only targets whose string literal keeps a
leading slash (`"/api/partner/..."`); the literal is recorded as observed.

Typed body fields are mirrored in `evidence/gateway-operations.json`
(`targets[].body.fields`). The two invoice targets return `Uint8List` from
`makeGatewayRequestForFile`; that binary shape is described by the `PdfResponse`
model in `models/responses.tsp` (content type `application/pdf`), not by a direct
operation.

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

## Response shapes

The wire body is what the gateway forwards back to the client. The repository
return is the client-side unwrapped value where the repository reads a named key.

| Target | Wire body | Repository return |
| --- | --- | --- |
| ReactivateTicket | map `GatewayResponse` | `Map<String, dynamic>` |
| TicketsHistory | model `TicketsHistoryResponse` | `List<TicketOrder>` |
| ParkingsHistory | model `ParkingsHistoryResponse` | `List<ParkingOrder>` |
| GetPartnerUserConfig | model `PartnerUserConfigResponse` | `Map<String, dynamic>` |
| GetTransferTicketsList | model `TransferTicketsListResponse` | `List<TransferableTicket>` |
| StartParking | model `ActiveParking` | `ActiveParking` |
| ActivateTicket | map `GatewayResponse` | `Map<String, dynamic>` |
| PurchaseTicket | map `GatewayResponse` | `Map<String, dynamic>` |
| AddBankCard | model `AddBankCardResponse` | `String` |
| SendPin | void `void` | `void` |
| ConfirmPin | model `PhoneLinkageStatus` | `PhoneLinkageStatus` |
| TransferTickets | void `void` | `void` |
| StopParking | model `ActiveParking` | `ActiveParking` |
| GetActiveParkings | model `ActiveParkingsResponse` | `({DateTime dateTime, List<ActiveParking> parkings})` |
| UpdateFcmDevice | void `void` | `void` |
| DeleteAccount | void `void` | `void` |
| RemoveBankCard | void `void` | `void` |
| GetParkingPrice | model `ParkingPriceResponse` | `double` |
| ParkingHistoryInvoice | binary `bytes` | `Uint8List` |
| TicketHistoryInvoice | binary `bytes` | `Uint8List` |
| VerifyPhoneNumberHHE | model `VerifyPhoneResponse` | `VerifyPhoneResponse` |
| GetExpiredTickets | model `PartnerTicketExpiredResponse` | `List<ClosedTicket>` |
| GetTickets | model `PartnerTicketResponse` | `PartnerTicketResponse` |
| GetTicketProducts | model `TicketsAndDiscountsResponse` | `TicketsAndDiscountsResponse?` |
| GetParkingConfig | model `ParsedResponse` | `List<ParkingConfig>?` |
| GetMigrationResults | model `PartnerTicketResponse` | `MigrationResults` |
| UnlinkLegacyAccount | void `void` | `void` |

### `TicketOrder`

Fields read by TicketOrder.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Key 'id' read with int check in TicketOrder. |
| `orderNumber` | string | Key 'orderNumber' read in TicketOrder. |
| `createTime` | string | Key 'createTime' read in TicketOrder. |
| `cost` | float64 | Key 'cost' read with num check in TicketOrder. |

### `ParkingOrder`

Fields read by ParkingOrder.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Key 'id' read with int check in ParkingOrder. |
| `zone` | string | Key 'zone' read in ParkingOrder. |
| `autoNumber` | string | Key 'autoNumber' read in ParkingOrder. |
| `startTime` | string | Key 'startTime' read in ParkingOrder. |
| `paymentCostSum` | float64 | Key 'paymentCostSum' read with num check in ParkingOrder. |
| `invoice` | string | Key 'invoice' read in ParkingOrder. |
| `zoneColor` | string | Key 'zoneColor' read in ParkingOrder. |

### `TransferableTicket`

Fields read by TransferableTicket.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `productId` | integer | Key 'productId' read with int check in TransferableTicket. |
| `discountId` | integer | Key 'discountId' read with int check in TransferableTicket. |
| `allowedQuantity` | integer | Key 'allowedQuantity' read with int check in TransferableTicket. |

### `ActiveParking`

Fields read by ActiveParking.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | float64 | Key 'id' read with num check in ActiveParking. |
| `autoNumber` | string | Key 'autoNumber' read in ActiveParking. |
| `zoneId` | float64 | Key 'zoneId' read with num check in ActiveParking. |
| `autoStopTime` | string | Key 'autoStopTime' read in ActiveParking. |
| `stopTime` | string | Key 'stopTime' read in ActiveParking. |
| `createTime` | string | Key 'createTime' read in ActiveParking. |
| `vehicleTypeId` | float64 | Key 'vehicleTypeId' read with num check in ActiveParking. |
| `paymentTypeId` | float64 | Key 'paymentTypeId' read with num check in ActiveParking. |
| `paymentCost` | float64 | Key 'paymentCost' read with num check in ActiveParking. |
| `cardId` | float64 | Key 'cardId' read with num check in ActiveParking. |

### `ClosedTicket`

Fields read by ClosedTicket.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | float64 | Key 'id' read with num check in ClosedTicket. |
| `productId` | float64 | Key 'productId' read with num check in ClosedTicket. |
| `discountId` | float64 | Key 'discountId' read with num check in ClosedTicket. |
| `date` | string | Key 'date' read in ClosedTicket. |

### `PhoneLinkageStatus`

Fields read by PhoneLinkageStatus.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `mticketLegacy` | boolean | Key 'mticketLegacy' read with bool check in PhoneLinkageStatus. |
| `mparkingLegacy` | boolean | Key 'mparkingLegacy' read with bool check in PhoneLinkageStatus. |

### `VerifyPhoneResponse`

Fields read by VerifyPhoneResponse.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `phoneNumber` | string | Key 'phoneNumber' read in VerifyPhoneResponse. |
| `mtisUserId` | float64 | Key 'mtisUserId' read with num check in VerifyPhoneResponse. |

### `PartnerTicketResponse`

Fields read by PartnerTicketResponse.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `currentTime` | string | Key 'currentTime' read in PartnerTicketResponse. |
| `paidTickets` | array<PaidTicket> | Key 'paidTickets' read as List in PartnerTicketResponse. |
| `activeTickets` | array<ActiveTicket> | Key 'activeTickets' read as List in PartnerTicketResponse. |
| `closedTickets` | array<ClosedTicket> | Key 'closedTickets' read as List in PartnerTicketResponse. |
| `expireSoonTickets` | array<ExpireSoonTicket> | Key 'expireSoonTickets' read as List in PartnerTicketResponse. |

### `PaidTicket`

Fields read by PaidTicket.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `productId` | float64 | Key 'productId' read with num check in PaidTicket. |
| `discountId` | float64 | Key 'discountId' read with num check in PaidTicket. |
| `count` | float64 | Key 'count' read with num check in PaidTicket. |

### `ActiveTicket`

Fields read by ActiveTicket.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | float64 | Key 'id' read with num check in ActiveTicket. |
| `productId` | float64 | Key 'productId' read with num check in ActiveTicket. |
| `activeFrom` | string | Key 'activeFrom' read in ActiveTicket. |
| `activeTo` | string | Key 'activeTo' read in ActiveTicket. |
| `qrCode` | string | Key 'qrCode' read in ActiveTicket. |
| `currentTime` | string | Key 'currentTime' read in ActiveTicket. |
| `qrCodeExpirationTime` | string | Key 'qrCodeExpirationTime' read in ActiveTicket. |
| `discountId` | float64 | Key 'discountId' read with num check in ActiveTicket. |

### `ExpireSoonTicket`

Fields read by ExpireSoonTicket.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `productId` | float64 | Key 'productId' read with num check in ExpireSoonTicket. |
| `validUntil` | string | Key 'validUntil' read in ExpireSoonTicket. |

### `TicketsAndDiscountsResponse`

Fields read by TicketsAndDiscountsResponse.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `products` | array<Product> | Key 'products' read as List in TicketsAndDiscountsResponse. |
| `discountTypes` | array<DiscountType> | Key 'discountTypes' read as List in TicketsAndDiscountsResponse. |
| `productGroups` | array<ProductGroup> | Key 'productGroups' read as List in TicketsAndDiscountsResponse. |

### `Product`

Product.fromJson at 0x99daa0; invoked for TicketsAndDiscountsResponse.products at 0x99da88.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Key 'id' checked as int at 0x99db08. |
| `discountTypeId` | integer | Key 'discountTypeId' checked as int at 0x99db64. |
| `price` | float64 | Key 'price' checked as num at 0x99dbc0. |
| `maxLimit` | integer | Key 'maxLimit' checked as int at 0x99dc4c. |
| `juduAppTitle_LT` | string | Key 'juduAppTitle_LT' checked as String? at 0x99dcac. |
| `juduAppSubTitle_LT` | string | Key 'juduAppSubTitle_LT' checked as String? at 0x99dd0c. |
| `juduAppTitle_EN` | string | Key 'juduAppTitle_EN' checked as String? at 0x99dd6c. |
| `juduAppSubTitle_EN` | string | Key 'juduAppSubTitle_EN' checked as String? at 0x99ddcc. |
| `validFrom` | string | Key 'validFrom' checked as String and parsed with DateTime.parse at 0x99de6c. |
| `validTo` | string | Key 'validTo' checked as String and parsed with DateTime.parse at 0x99df0c. |

### `ProductGroup`

Fields read by ProductGroup.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | float64 | Key 'id' read with num check in ProductGroup. |
| `lt` | string | Key 'lt' read in ProductGroup. |
| `en` | string | Key 'en' read in ProductGroup. |
| `sub_LT` | string | Key 'sub_LT' read in ProductGroup. |
| `sub_EN` | string | Key 'sub_EN' read in ProductGroup. |
| `subGroups` | array<ProductGroup> | Key 'subGroups' read as List in ProductGroup. |
| `ticketTypes` | array<TicketType> | Key 'ticketTypes' read as List in ProductGroup. |
| `productIds` | array<float64> | Key 'productIds' read as List in ProductGroup. |

### `TicketType`

Fields read by TicketType.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `lt` | string | Key 'lt' read in TicketType. |
| `en` | string | Key 'en' read in TicketType. |
| `sub_LT` | string | Key 'sub_LT' read in TicketType. |
| `sub_EN` | string | Key 'sub_EN' read in TicketType. |
| `subTypes` | array<TicketType> | Key 'subTypes' read as List in TicketType. |
| `productIds` | array<float64> | Key 'productIds' read as List in TicketType. |

### `DiscountType`

Fields read by DiscountType.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | float64 | Key 'id' read with num check in DiscountType. |
| `title` | string | Key 'title' read in DiscountType. |

### `ParkingConfig`

Fields read by ParkingConfig.fromJson/fromMap in the client model.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Key 'id' read with int check in ParkingConfig. |
| `name` | string | Key 'name' read in ParkingConfig. |
| `confidential_name` | string | Key 'confidential_name' read in ParkingConfig. |
| `description` | string | Key 'description' read in ParkingConfig. |
| `descriptionFull` | string | Key 'descriptionFull' read in ParkingConfig. |
| `work_days` | string | Key 'work_days' read in ParkingConfig. |
| `color` | string | Key 'color' read in ParkingConfig. |
| `orderInitializationType` | integer | Key 'orderInitializationType' read with int check in ParkingConfig. |
| `payTimeLimit` | integer | Key 'payTimeLimit' read with int check in ParkingConfig. |
| `price` | float64 | Key 'price' read with num check in ParkingConfig. |
| `isOpenLot` | boolean | Value compared against true at 0xba3124-0xba316c; no IsType_bool check. |

### `TicketsHistoryResponse`

gatewayTicketsHistory reads key ticketOrders at 0x96fc70.

| Field | Type | Evidence |
| --- | --- | --- |
| `ticketOrders` | array<TicketOrder> | Key 'ticketOrders' read as a List at 0x96fc70. |

### `ParkingsHistoryResponse`

gatewayParkingsHistory reads key parkings at 0x970b64.

| Field | Type | Evidence |
| --- | --- | --- |
| `parkings` | array<ParkingOrder> | Key 'parkings' read as a List at 0x970b64. |

### `TransferTicketsListResponse`

gatewayGetTransferTicketsList reads key tickets at 0x9a8b7c.

| Field | Type | Evidence |
| --- | --- | --- |
| `tickets` | array<TransferableTicket> | Key 'tickets' read as a List at 0x9a8b7c. |

### `ActiveParkingsResponse`

gatewayGetActiveParkings reads parkingResponses and dateTime at 0xba6ca4-0xba7048.

| Field | Type | Evidence |
| --- | --- | --- |
| `parkingResponses` | array<ActiveParking> | Key 'parkingResponses' read as a List at 0xba6ca4. |
| `dateTime` | string | Key 'dateTime' read as String and parsed with DateTime.parse at 0xba6fe4-0xba7048. |

### `PartnerTicketExpiredResponse`

partner_ticket_expired_response.dart reads closedTickets.

| Field | Type | Evidence |
| --- | --- | --- |
| `closedTickets` | array<ClosedTicket> | Key 'closedTickets' read as a List in PartnerTicketExpiredResponse.fromJson. |

### `AddBankCardResponse`

gatewayAddBankCard reads goToUrl at 0xa66d00 and returns it as String.

| Field | Type | Evidence |
| --- | --- | --- |
| `goToUrl` | string | Key 'goToUrl' read at 0xa66d00. |

### `ParkingPriceResponse`

gatewayGetParkingPrice reads paymentCost at 0xbd9570 and returns it as double.

| Field | Type | Evidence |
| --- | --- | --- |
| `paymentCost` | float64 | Key 'paymentCost' read at 0xbd9570. |

### `ParsedResponse`

ParsedResponse.fromJson parses the api/partner/parking/config gateway reply at 0xbbb92c. Its map.mapUrl points to a ZIP parking-zone database fetched by _fetchParkingZonesFromUrl 0xbbd784 and decoded with ZipDecoder at 0xbbd868.

| Field | Type | Evidence |
| --- | --- | --- |
| `zones` | Record<unknown> | Key 'zones' read as Map<String,dynamic> by ParsedResponse.fromJson. |
| `apps` | array<Record<unknown>> | Key 'apps' read as List by ParsedResponse.fromJson. |
| `info` | Record<unknown> | Key 'info' read as Map<String,dynamic> by ParsedResponse.fromJson. |
| `map` | Record<unknown> | Key 'map' read as Map<String,dynamic> by ParsedResponse.fromJson. |
| `vehicleTypes` | Record<unknown> | Key 'vehicleTypes' read as Map<String,dynamic> by ParsedResponse.fromJson. |
| `locations` | Record<unknown> | Key 'locations' read as Map<String,dynamic> by ParsedResponse.fromJson. |
| `owners` | array<Record<unknown>> | Key 'owners' read as List by ParsedResponse.fromJson. |
| `termsAndConditionsVersion` | float64 | Key 'termsAndConditionsVersion' read with a num check by ParsedResponse.fromJson. |

### `PartnerUserConfigResponse`

payment_method_provider reads mobile, operatorName, phoneNumber and bankCards from the api/partner/user/config reply.

| Field | Type | Evidence |
| --- | --- | --- |
| `mobile` | Record<unknown> | Key 'mobile' read as Map at 0x98e9cc. |
| `operatorName` | string | Key 'operatorName' read as String at 0x98ea50. |
| `phoneNumber` | string | Key 'phoneNumber' read as String at 0x98eab0. |
| `bankCards` | array<Record<unknown>> | Key 'bankCards' read at 0x98eba0. |

