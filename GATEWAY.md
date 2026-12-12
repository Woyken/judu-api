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

Authenticated read-only sample; parking order fields.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `zone` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `autoNumber` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `startTime` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `startPayTime` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `endPayTime` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `paymentTimeSum` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `paymentCostSum` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `currency` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `paymentType` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `status` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `startedBySms` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locationName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `invoice` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `zoneCode` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `zoneColor` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `TransferableTicket`

Authenticated read-only sample; transferable-ticket fields.

| Field | Type | Evidence |
| --- | --- | --- |
| `productId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `title` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `discountId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `quantity` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `allowedQuantity` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `status` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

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

Authenticated read-only sample; closed-ticket fields.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `productId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `title` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `subTitle` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `discountId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `price` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `status` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `date` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `activateTime` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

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

Authenticated read-only sample; ticket/account envelope.

| Field | Type | Evidence |
| --- | --- | --- |
| `currentTime` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `productVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `paymentVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `serviceAgreementVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `infoVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `websiteVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `currency` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locationVersion` | string \| null | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ownersVersion` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `systemTransferLimit` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `paidTickets` | array<PaidTicket> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `activeTickets` | array<ActiveTicket> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `closedTickets` | array<ClosedTicket> \| null | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `expireSoonTickets` | array<ExpireSoonTicket> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `PaidTicket`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `productId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `discountId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `count` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locationId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ownerId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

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

Product.fromJson at 0x99daa0; authenticated read-only sample supplied the complete product fields.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `discountTypeId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `price` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `title` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `subTitle` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `maxLimit` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `sort` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `validFrom` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `validTo` | string \| null | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `status` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `quickActivation` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ownerId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ownerName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locationId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locationName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `minutes` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `weekends` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `vatPercent` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `days` | integer \| null | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `category` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `juduAppTitle_LT` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `juduAppSubTitle_LT` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `juduAppTitle_EN` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `juduAppSubTitle_EN` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `showInShoppingCart` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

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

Authenticated read-only sample; discount type fields.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `title` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `description` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `percent` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `valid` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ownerId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locationId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locationName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ownerName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `sort` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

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

Authenticated read-only sample; paged ticket-order envelope.

| Field | Type | Evidence |
| --- | --- | --- |
| `totalCount` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `skip` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `take` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ticketOrders` | array<TicketOrder> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `ParkingsHistoryResponse`

Authenticated read-only sample; paged parking-order envelope.

| Field | Type | Evidence |
| --- | --- | --- |
| `totalCount` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `skip` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `take` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `parkings` | array<ParkingOrder> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `TransferTicketsListResponse`

gatewayGetTransferTicketsList reads key tickets at 0x9a8b7c.

| Field | Type | Evidence |
| --- | --- | --- |
| `tickets` | array<TransferableTicket> | Key 'tickets' read as a List at 0x9a8b7c. |

### `ActiveParkingsResponse`

Authenticated read-only sample; active-parking envelope.

| Field | Type | Evidence |
| --- | --- | --- |
| `dateTime` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `mapVersion` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `serviceTimestampMaxDayLimit` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `serviceZoneVersion` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `currency` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `serviceAppVersion` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `serviceAgreementVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `serviceInfoNumberVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `selfServiceUrlVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `parkingResponses` | array<ActiveParking> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `activeParkingsCount` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `PartnerTicketExpiredResponse`

Authenticated read-only sample; paged expired-ticket envelope.

| Field | Type | Evidence |
| --- | --- | --- |
| `totalCount` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `skip` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `take` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `closedTickets` | array<ClosedTicket> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `paidTickets` | array<PaidTicket> \| null | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `activeTickets` | array<ActiveTicket> \| null | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `expireSoonTickets` | array<ExpireSoonTicket> \| null | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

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

ParsedResponse.fromJson parses the api/partner/parking/config gateway reply at 0xbbb92c; authenticated read-only sample supplied the field set. Its map.mapUrl points to a ZIP parking-zone database fetched at 0xbbd784 and decoded with ZipDecoder at 0xbbd868.

| Field | Type | Evidence |
| --- | --- | --- |
| `zones` | Zones | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `apps` | array<Record<unknown>> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `info` | Info | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `map` | MapData | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `vehicleTypes` | VehicleTypes | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locations` | Locations | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `owners` | array<Owner> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `termsAndConditionsVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `showBanner` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `PartnerUserConfigResponse`

Authenticated read-only sample; partner user config.

| Field | Type | Evidence |
| --- | --- | --- |
| `bankCards` | array<BankCard> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `banks` | array<Bank> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `mobile` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `mobileRevalidateRequired` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `phoneNumber` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ticketPaymentTypes` | array<PaymentTypeSelection> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `parkingPaymentTypes` | array<PaymentTypeSelection> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `termsAndConditionsVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `oldUserAccountIsMerged` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `user` | UserAccount | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `BankCard`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `cardName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `expiryDate` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `pan` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `scheme` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `paymentTypeId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `Bank`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `name` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `logoUrl` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `description` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `selected` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `paymentTypeId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `PaymentTypeSelection`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `paymentTypeId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `selected` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `selectedId` | integer \| null | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `UserAccount`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `userId` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `email` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `phoneNumber` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `firstName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `lastName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `legal` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `legalName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `registryNumber` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `vatNumber` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `address` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `city` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `country` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `selfEmployedCertificateNumber` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locale` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `hasLegacyUserId` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `legacyPhoneNumber` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `newsletter1` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `personalizedAds` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `Zones`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `version` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `zones` | array<Zone> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `Zone`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `name` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `confidentialName` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `description` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `price` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `timeStart` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `timeEnd` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `workDays` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `payTimeLimit` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `color` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `sort` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locationId` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `ownerId` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `maxParkingDays` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `isOpenLot` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `orderInitializationType` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `descriptionFull` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `payTypes` | array<PayType> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `PayType`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `name` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `id` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `Info`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `serviceAgreementVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `serviceAgreement` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `infoVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `infoNumber` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `websiteVersion` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `website` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `MapData`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `version` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `mapUrl` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `Locations`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `version` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locations` | array<Location> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `Location`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `name` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `valid` | boolean | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `latitude` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `longitude` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `latitudeDelta` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `longitudeDelta` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `VehicleTypes`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `version` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `items` | array<VehicleTypeItem> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `VehicleTypeItem`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | float64 | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `name` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

### `Owner`

Authenticated read-only sample.

| Field | Type | Evidence |
| --- | --- | --- |
| `id` | integer | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `name` | string | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |
| `locations` | array<int64> | Observed in an authenticated read-only JUDU gateway response on 2026-12-12; field name and wire type from the JSON body. |

