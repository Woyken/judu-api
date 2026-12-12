# Live vehicle WebSocket

The client has exactly one WebSocket channel, used to display live vehicle
positions on the map.

| Property | Value | Evidence |
| --- | --- | --- |
| URL | `wss://avl.judu.lt:5001/ws/vehicles` | literal at 0x6ebee4 in `bus_websocket_service.dart` |
| Transport | WebSocket over TLS, no subprotocol | `Uri.parse(url)` at 0x6ebee4 then `AdapterWebSocketChannel.connect` at 0x6ebef8 with one positional argument |
| Credentials | none | `connect` receives only the URI; no headers map is built |
| Client → server frames | text, JSON | `jsonEncode` at 0x6eb93c then sink `add` at 0x6eb948 |
| Server → client frames | binary, protobuf | `_handleMessage` 0x6f14c0 rejects non-binary frames (0x6f1594) and calls `Envelope.fromBuffer` (0x6f15e0) |
| Lifecycle | opened on demand by `LiveBusLocationProvider`, closed on dispose | `BusWebSocketService.connect` 0x6ebe84, `disconnect` 0x6ec0e8, service constructed in `locators.dart` 0x7130e4 |

The channel is catalogued as `channels[0]` (`LiveVehiclePositions`) in
`evidence/endpoints.json`. The schema below is taken from the generated protobuf
classes in `package:judu/logic/data_models/protos/realtime.pb.dart`, not from a
`.proto` file shipped in the APK.

## Client → server: JSON subscribe

`BusWebSocketService.sendSubscribe` (0x6eb2c0) builds a map and writes its JSON
encoding to the socket. `LiveBusLocationProvider._sendSubscribe` (0x6eb134)
calls it after the connection opens and again when the viewport or route filters
change.

```json
{
  "type": "subscribe",
  "viewport": {
    "minLat": 54.6,
    "maxLat": 54.8,
    "minLon": 25.1,
    "maxLon": 25.4,
    "zoom": 12
  },
  "routefilter": [
    { "route": "1", "side": "0" }
  ]
}
```

| Field | Type | Notes | Evidence |
| --- | --- | --- | --- |
| `type` | string | constant `subscribe` | keys at 0x6eb46c / 0x6eb484 |
| `viewport` | object | camera bounds plus rounded zoom | key 0x6eb6ec, map type 0x6eb6d4 |
| `viewport.minLat` | double | map is `Map<String, num>` | key 0x6eb4a0, map type 0x6eb6d4 |
| `viewport.maxLat` | double | | key 0x6eb510 |
| `viewport.minLon` | double | | key 0x6eb578 |
| `viewport.maxLon` | double | | key 0x6eb5e4 |
| `viewport.zoom` | integer | camera zoom passed through `round()` at 0x6eb664 | key 0x6eb64c |
| `routefilter` | array of object | omitted entirely when the caller passes no filters (null check 0x6eb718) | key 0x6eb90c; list type at 0x6eb720 |
| `routefilter[].route` | string | | key 0x6eb82c |
| `routefilter[].side` | string | | key 0x6eb848 |

No unsubscribe or other client message type was found; `subscribe` is the only
message-type literal in the service.

## Server → client: protobuf `Envelope`

Every binary frame is decoded as `Envelope`. `_handleMessage` switches on
`whichPayload` (0x6f15ec): a `control` payload becomes a `BusWsControl` event
(0x6f1604), a `snapshot` payload becomes a `BusWsSnapshot` event (0x6f1780), and
an envelope with neither payload is logged and dropped (0x6f17c0).

| # | Field | Type | Wire type | Notes |
| --- | --- | --- | --- | --- |
| 1 | `protocolVersion` | int | varint | exact integer declaration (int32/sint32/uint32) not proven |
| 2 | `serverTimestampMs` | int64 | varint | read via `$_getI64` (0x6f1644) and compared with the last accepted snapshot |
| 3 | `control` | `ControlMessage` | length-delimited | oneof `payload` |
| 4 | `snapshot` | `SnapshotMessage` | length-delimited | oneof `payload` |

Evidence: `Envelope._i` 0xab6ce0; `aOM<ControlMessage>` 0xab6dd0;
`aOM<SnapshotMessage>` 0xab6e04; stale snapshots are discarded using the
timestamp (log at 0x6f16f0).

### `SnapshotMessage`

| # | Field | Type | Wire type | Notes |
| --- | --- | --- | --- | --- |
| 1 | `vehicles` | repeated `VehicleSnapshot` | length-delimited | read via `SnapshotMessage.vehicles` (0x718e78) |

Evidence: `SnapshotMessage._i` 0xab7018, `pPM<VehicleSnapshot>` 0xab7088.

### `ControlMessage`

| # | Field | Type | Wire type | Notes |
| --- | --- | --- | --- | --- |
| 1 | `type` | string | length-delimited | getter `$_getSZ(0)` 0x713f38 |
| 2 | `message` | string | length-delimited | getter `$_getSZ(1)` 0x713e4c |

Evidence: `ControlMessage._i` 0xab6f58.

### `VehicleSnapshot`

| # | Field | Type | Wire type | Notes |
| --- | --- | --- | --- | --- |
| 1 | `vehicleId` | int | varint | live-vehicle key, `$_getIZ(0)` 0x714118 |
| 2 | `transportType` | string | length-delimited | `$_getSZ(1)` 0x718e28, passed to `BusType.fromSnapshot` |
| 3 | `route` | string | length-delimited | `$_getSZ(2)` 0x718e08 |
| 4 | `latitudeE6` | int | varint | micro-degrees: divided by 1e6 at 0x714130 |
| 5 | `longitudeE6` | int | varint | micro-degrees: divided by 1e6 at 0x71414c |
| 6 | `heading` | int | varint | unit unknown; no read located in reachable code |
| 7 | `side` | string | length-delimited | `$_getSZ(6)` 0x718e18 |

Evidence: `VehicleSnapshot._i` 0xab7164 (`aI` 0xab71c4 / 0xab7204 / 0xab721c /
0xab7234, `aOS` 0xab71d8 / 0xab71ec / 0xab7248).

## Unknowns

- The protobuf package name is stored in a `PackageName` instance and was not
  decoded; the wire format does not depend on it.
- Exact scalar declarations inside the int family are not proven; the app-side
  accessors read them as `int`/`Int64` and the wire type is varint either way.
- The meaning of `heading` (degrees, decidegrees, or something else) is not
  established by the client code.
- `control.type` and `control.message` string values are server-defined; the
  client forwards them and does not branch on them.
