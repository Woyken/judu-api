# Parking-zones database body

The parking-zones screen fetches a JSON document from a URL returned inside the
`api/partner/parking/config` gateway response. That URL is server-controlled, so
it is not a fixed OpenAPI path, but the body shape is statically visible in the
client's generated parking models.

Evidence: `parking_zones_service._fetchParkingZonesFromUrl` at 0xbbd784 reads the
URL and parses the body into `ParsedResponse.fromJson`; the models live in
`package:judu/data/models/parking_models.dart`.

## `ParsedResponse`

| Field | Type |
| --- | --- |
| `zones` | `Zones` |
| `apps` | `List` |
| `info` | `Info` |
| `map` | `MapData` |
| `vehicleTypes` | `VehicleTypes` |
| `locations` | `Locations` |
| `owners` | `Owner[]` |
| `termsAndConditionsVersion` | `float64` |

## `Zones` / `Zone` / `PayType`

`Zones`: `version` string, `zones` `Zone[]`.

| `Zone` field | Type |
| --- | --- |
| `id` | float64 |
| `name` | string |
| `confidentialName` | string |
| `description` | string |
| `price` | float64 |
| `timeStart` | float64 |
| `timeEnd` | float64 |
| `workDays` | string |
| `payTimeLimit` | float64 |
| `color` | string |
| `sort` | float64 |
| `locationId` | float64 |
| `ownerId` | float64 |
| `maxParkingDays` | float64 |
| `isOpenLot` | boolean |
| `orderInitializationType` | float64 |
| `descriptionFull` | string |
| `payTypes` | `PayType[]` |

`PayType`: `name` string, `id` float64.

## `Locations` / `Location`

`Locations`: `version` string, `locations` `Location[]`.

| `Location` field | Type |
| --- | --- |
| `id` | float64 |
| `name` | string |
| `valid` | boolean |
| `latitude` | float64 |
| `longitude` | float64 |
| `latitudeDelta` | float64 |
| `longitudeDelta` | float64 |

## `VehicleTypes` / `VehicleTypeItem`

`VehicleTypes`: `version` string, `items` `VehicleTypeItem[]`.

`VehicleTypeItem`: `id` float64, `name` string.

## `MapData` / `Info` / `Owner`

- `MapData`: `version` string, `mapUrl` string.
- `Info`: `serviceAgreementVersion` float64, `serviceAgreement` string,
  `infoVersion` float64, `infoNumber` string, `websiteVersion` float64,
  `website` string.
- `Owner`: `id` float64, `name` string, `locations` `integer[]` (location ids; `_$OwnerFromJson` maps with `TypeArguments: <int>` at 0xbcb708 and `toInt()` at 0xbcb7ac).
