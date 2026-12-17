# OpenRailwayMap Vector Map Styles

This repository contains the visualization of railway infrastructure, speed limits, train protection, electrification and railway gauges using vector-based tiles and a web-based user interface. 

Documentation can be found on the [OpenStreetMap Wiki](https://wiki.openstreetmap.org/wiki/OpenRailwayMap).

## Architecture

This repository aims to contain all code, configuration and tooling for the OpenRailwayMap.

- Data is provided by [OpenStreetMap](https://www.openstreetmap.org/about) and [OpenHistoricalMap](https://www.openhistoricalmap.org/about).
- Data is stored in a [PostgreSQL](https://www.postgresql.org/) database, augmented by [PostGIS](https://postgis.net/) for spatial features.
- Data is imported from the OpenStreetMap data files to PostgreSQL using [Osm2pgsql](https://osm2pgsql.org/).
- Vector tiles are rendered from the database with [Martin](https://martin.maplibre.org/) (part of the [MapLibre initiative](https://maplibre.org/)) in the MBtiles format and converted to PMTiles using [ProtoMaps PMTiles](https://docs.protomaps.com/pmtiles/).
- The user interface uses [MapLibre GL JS](https://maplibre.org/maplibre-gl-js/docs/) to visualize the map content.
- The style is specified using the [MapLibre Style Specification](https://maplibre.org/maplibre-style-spec/).
- [Docker](https://www.docker.com/) is used to package the software and data for local development and deployment.
- Continuous Integration and daily data updates are done using [Github Actions](https://docs.github.com/en/actions).

## Changes from the CartoCSS style

A number of changes have been made from the [upstream `OpenRailwayMap-CartoCSS` project](https://github.com/OpenRailwayMap/OpenRailwayMap-CartoCSS):
- The raster tiles have been replaced with vector tiles.
- MapCSS and Mapnik have been replaced with the MapLibre Style Specification and Martin.
- Database views have been collapsed into single views to minimize data transfer.
- Lua code is used to minimize imported data, while retaining the ability to change the database views for adding new features. 
- Visualization of additional signalling has been added.
- Direction of railway signals has been added.
- Fixes have been made for non-functional visualization rules.
- The API runs from a Docker container from static PostgreSQL data optimized for searching.

Upstream changes will be merged into this project.

## API

The API has been adapted from [the OpenRailwayMap API](https://github.com/OpenRailwayMap/OpenRailwayMap-api). The API powers the search in the OpenRailwayMap UI, and provides facility (stations, halts, tram stops, yards, sidings, crossovers, including disused, abandoned, razed, proposed and under construction) searches by name and reference and milestone searches by combination of line number and mileage. The searches are full text, based on PostgreSQL's full text search functionalities.

The API documentation can be found at https://openrailwaymap.app/api.html. You can also view [the raw OpenAPI specification](proxy/api/openapi.yaml).

## Overlays

An overlay patches the map's data, for example with a proposal for new infrastructure. Paste it into the overlay field of the configuration, or put it in the page URL as `#overlay-base64=<base64>` (URL-encoded base64 of the overlay's JSON text, or of its gzip, which keeps the link short; the field does that). The overlay is then part of the page URL, so links to it can be shared, and nothing needs to be hosted. A large overlay can instead be hosted, and linked to as `#overlay-url=<url>` (URL-encoded), its JSON text or its gzip; the server must allow the map's origin to fetch it (CORS), unless it is the map's own.

An overlay is an object keyed by tile layer, each value the patch to that layer: `added`, a GeoJSON FeatureCollection of new features, and `removed`, one of the existing features the overlay replaces. The map applies the patch to its vector tiles as they load, with the `union` and `difference` source types of the MapLibre GL JS it is built with. Added features carry the properties that tile layer's features have, so they are drawn by the map's own style as tiled data, including in the popup shown when one is clicked. For example a proposed track replacing an existing one, a station and a platform:

```json
{
  "railway_line_high": {
    "added": {"type": "FeatureCollection", "features": [
      {"type": "Feature", "properties": {"feature": "rail", "state": "proposed", "usage": "main", "highspeed": false, "name": "New line"}, "geometry": {"type": "LineString", "coordinates": [[4.9, 52.37], [4.95, 52.38]]}}
    ]},
    "removed": {"type": "FeatureCollection", "features": [
      {"type": "Feature", "id": 123456, "properties": {"railway": "rail", "usage": "main"}, "geometry": {"type": "LineString", "coordinates": [[4.9, 52.37], [4.94, 52.375], [4.95, 52.38]]}}
    ]}
  },
  "standard_railway_grouped_stations": {
    "added": {"type": "FeatureCollection", "features": [
      {"type": "Feature", "properties": {"feature": "station", "state": "proposed", "station_size": "medium", "name": "New station", "label": "New station"}, "geometry": {"type": "Polygon", "coordinates": [[[4.92, 52.374], [4.93, 52.374], [4.93, 52.376], [4.92, 52.376], [4.92, 52.374]]]}}
    ]}
  },
  "standard_railway_platforms": {
    "added": {"type": "FeatureCollection", "features": [
      {"type": "Feature", "properties": {"feature": "platform", "state": "proposed"}, "geometry": {"type": "Polygon", "coordinates": [[[4.921, 52.3745], [4.929, 52.3745], [4.929, 52.3748], [4.921, 52.3748], [4.921, 52.3745]]]}}
    ]}
  }
}
```

The tile layers and their properties are those of the [Martin tile functions](martin/configuration.yml); `railway_line_high` (tracks), `standard_railway_grouped_stations` and `standard_railway_text_stations` (stations) and `standard_railway_platforms` are the useful ones. A removed feature is identified by its GeoJSON `id`, the `id` property of the tile layer's features: an OSM id in most layers, a string naming the OSM object in others, such as `node-276233001-train-train-station` for a station or `way-321219461` for a platform; tracks (`railway_line_high`) are identified by OSM way id. An object drawn by several tile layers, such as a station with its labels, must be removed from each of them. The map uses only the ids; the rest of a removed feature (its geometry and properties, or `null`) records what the overlay was made against, so an overlay whose removed features no longer match the data, for example after a way was split, can be noticed and updated.

The format is described by the JSON Schema [features/schema/overlay.yaml](features/schema/overlay.yaml), which refers to the [GeoJSON schema](https://github.com/geojson/schema). Every FeatureCollection in an overlay is plain GeoJSON, so other GeoJSON tools can show what a proposal adds and what it removes.

## Mapping presets

Presets for [JOSM](https://josm.openstreetmap.de/) and [Vespucci](https://vespucci.io/) are generated for mapping assistance. The preset is available for download on https://openrailwaymap.app/preset.zip. The preset is also available directly from the [Tagging Presets register in JOSM Preferences](https://josm.openstreetmap.de/wiki/Help/Preferences/TaggingPresetPreference). [Vespucci](https://vespucci.io/help/en/Presets/) can use the same presets for mobile mapping.

## Contributing

Contributions are welcome!

There are multiple ways to contribute to this project:
- Improving the code and/or tooling.
- Providing more details for visualization on the map, for the infrastructure, speed limit, train protection, electrification or gauge layer.
- Providing icons for visualizing features on the map.
- Providing user interface improvements.
- Providing technical or user documentation.
- Support OpenRailwayMap financially, through [*Github Sponsors*](https://github.com/sponsors/hiddewie) or [*Buy Me a Coffee*](https://buymeacoffee.com/hiddewie).

View the [contribution documentation](CONTRIBUTING.md) for details.

## Development

To run the OpenRailwayMap locally, you can import OpenStreetMap data and run the tile and web server locally.

View the [setup documentation](SETUP.md) for details.

## Deployment

The [deployment documentation](deployment/README.md) describes how the OpenRailwayMap is deployed to https://openrailwaymap.app using [Github Actions](https://docs.github.com/en/actions), Cloudflare and a server running the software. View [the usage policy of the OpenRailwayMap services](USAGE.md).

## License

Copyright © 2024–2025 Hidde Wieringa

The [original map style (CartoCSS)](https://github.com/OpenRailwayMap/OpenRailwayMap-CartoCSS/)
is copyright © 2017–2019 Michael Reichert

The [original map style (MapCSS)](https://github.com/OpenRailwayMap/OpenRailwayMap/tree/master/styles)
is Copyright © 2012 Alexander Matheisen

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with
this program. If not, see http://www.gnu.org/licenses/.
