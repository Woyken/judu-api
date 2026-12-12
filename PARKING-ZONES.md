# Parking-zones database body

The `api/partner/parking/config` gateway reply is parsed directly into
`ParsedResponse` (`getUpdatedZonesData`, 0xbbb92c). Its `map.mapUrl` value points
to a server-controlled ZIP parking-zone database; the client fetches that URL
(`_fetchParkingZonesFromUrl`, 0xbbd784), decodes the ZIP (`ZipDecoder`, 0xbbd868)
and extracts the database (`ParkingZonesDatabaseExtractor.parseDatabase`,
0xbbd918). The generated models live in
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
| `showBanner` | `integer` |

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
