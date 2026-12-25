#!/bin/bash

set -e
set -o pipefail

# Filter the data for more efficient import
# Store the filtered data for future use in the data directory
OSM2PGSQL_INPUT_FILE="/data/${OSM2PGSQL_DATAFILE:-data.osm.pbf}"
OSM2PGSQL_FILTERED_FILE="/data/filtered/${OSM2PGSQL_DATAFILE:-data.osm.pbf}"
OSM2PGSQL_TIMESTAMP_FILE="${OSM2PGSQL_FILTERED_FILE}.timestamp"

# For debugging, add --echo-queries
PSQL="psql --dbname gis --variable ON_ERROR_STOP=on --pset pager=off"

function filter_data() {
  if [[ ! -f "$OSM2PGSQL_FILTERED_FILE" ]]; then
    echo " == Filtering data from $OSM2PGSQL_INPUT_FILE to $OSM2PGSQL_FILTERED_FILE == "

    if [[ ! -f "$OSM2PGSQL_INPUT_FILE" ]]; then
      echo "Input file $OSM2PGSQL_INPUT_FILE does not exist, aborting."
      exit 1
    fi

    mkdir -p "$(dirname "$OSM2PGSQL_FILTERED_FILE")"

    osmium tags-filter \
      "$OSM2PGSQL_INPUT_FILE" \
      --output "$OSM2PGSQL_FILTERED_FILE" \
      --expressions osmium-tags-filter
  fi

  if [[ ! -f "$OSM2PGSQL_TIMESTAMP_FILE" ]] && [[ -f "$OSM2PGSQL_INPUT_FILE" ]]; then
    echo " - Outputting OpenStreetMap data timestamp into $OSM2PGSQL_TIMESTAMP_FILE - "

    osmium fileinfo \
      --get header.option.timestamp \
      "$OSM2PGSQL_INPUT_FILE" \
      > "$OSM2PGSQL_TIMESTAMP_FILE"
  fi
}

function import_db() {
  echo " == Importing data (${OSM2PGSQL_NUMPROC:-4} processes) == "
  # Importing data to a database
  osm2pgsql \
    --create \
    --database gis \
    --drop \
    --output flex \
    --style osm2pgsql-openrailwaymap.lua \
    --number-processes "${OSM2PGSQL_NUMPROC:-4}" \
    "$OSM2PGSQL_FILTERED_FILE"

  if [[ -f "$OSM2PGSQL_TIMESTAMP_FILE" ]]; then
    import_timestamp="$(cat "$OSM2PGSQL_TIMESTAMP_FILE")"
    echo " - Setting import timestamp to $import_timestamp - "
    $PSQL -c "update osm2pgsql_properties set \"value\"='$import_timestamp' where property='import_timestamp';"
  fi
}

function update_datafile() {
  # This command may exit with non-zero exit codes
  #   in case there are more updates, or if no updates were performed
  # This uses the replication server as defined in the input file
  pyosmium-up-to-date \
    -v \
    --tmpdir /tmp \
    --force-update-of-old-planet \
    --size 10000 \
    -o "/tmp/data.osm.pbf" \
    "$OSM2PGSQL_FILTERED_FILE"  \
      || true

  [[ ! -f "/tmp/data.osm.pbf" ]] \
    || mv "/tmp/data.osm.pbf" "$OSM2PGSQL_FILTERED_FILE"

  # Ensure the data file is filtered to contain only interesting data
  osmium tags-filter \
    "$OSM2PGSQL_FILTERED_FILE" \
    --output "/tmp/data.osm.pbf" \
    --expressions osmium-tags-filter \
      && mv "/tmp/data.osm.pbf" "$OSM2PGSQL_FILTERED_FILE"
}

function reduce_data() {
  echo " - Platform removal - "
  # Remove platforms which are not near any railway line, and also not part of any railway route
  $PSQL -c "delete from platforms p where not exists(select rp.platform_id from route_platform rp where rp.platform_id = p.id) and not exists(select * from railway_line l where st_dwithin(p.way, l.way, 20));"
}

function transform_data() {
  echo " - Yard landuse - "
  # Yard nodes which are contained in a landuse=railway area, assume the landuse area as yard geometry.
  $PSQL -c "update stations s set way = l.way from landuse l where ST_Within(s.way, l.way) and feature = 'yard' and GeometryType(s.way) = 'POINT' and s.osm_type = 'N';"

  echo " - Station usage - "
  # Define the usage of a station as the usage of the most important railway line
  $PSQL -c "update stations s set usage = 'main' where s.usage is null and exists(select * from railway_line rl where ST_DWithin(s.way, rl.way, 100) and rl.usage = 'main') and s.feature IN ('station', 'halt') and s.station = 'train' and s.state = 'present'"
  $PSQL -c "update stations s set usage = 'branch' where s.usage is null and exists(select * from railway_line rl where ST_DWithin(s.way, rl.way, 100) and rl.usage = 'branch') and s.feature IN ('station', 'halt') and s.station = 'train' and s.state = 'present'"
  $PSQL -c "update stations s set usage = 'tourism' where s.usage is null and exists(select * from railway_line rl where ST_DWithin(s.way, rl.way, 100) and rl.usage = 'tourism') and s.feature IN ('station', 'halt') and s.station = 'train' and s.state = 'present'"
}

function create_update_functions_views() {
  echo " == Post processing imported data == "

  # Functions
  echo " - Tile functions - "
  $PSQL -f sql/tile_functions.sql
  echo " - API facility functions - "
  $PSQL -f sql/api_facility_functions.sql
  echo " - API milestone functions - "
  $PSQL -f sql/api_milestone_functions.sql

  # YAML data
  echo " - Signal features - "
  $PSQL -f sql/signal_features.sql
  echo " - Operators - "
  $PSQL -f sql/operators.sql

  # Post processing
  echo " - Linking views - "
  $PSQL -f sql/linking_views.sql
  echo " - Station importance - "
  $PSQL -f sql/get_station_importance.sql
  echo " - Update station importance - "
  $PSQL -f sql/update_station_importance.sql
  osm2pgsql-gen \
    --database gis \
    --style osm2pgsql-openrailwaymap.lua
  echo " - Clustered stations - "
  $PSQL -f sql/stations_clustered.sql
  echo " - Grouped railway lines - "
  $PSQL -f sql/railway_line.sql
  echo " - Routes - "
  $PSQL -f sql/routes.sql
  echo " - Diagnostics - "
  $PSQL -f sql/diagnostics.sql

  # Tile and API views on processed data
  echo " - Tile views - "
  $PSQL -f sql/tile_views.sql
  echo " - API facility views - "
  $PSQL -f sql/api_facility_views.sql
}

function refresh_materialized_views() {
  echo " == Updating materialized views == "
  echo " - Operators - "
  $PSQL -f sql/update_operators.sql
  echo " - Signal features - "
  $PSQL -f sql/update_signal_features.sql
  echo " - Linking views - "
  $PSQL -f sql/update_linking_views.sql
  echo " - Update station importance - "
  $PSQL -f sql/update_station_importance.sql
  osm2pgsql-gen \
    --database gis \
    --style osm2pgsql-openrailwaymap.lua
  echo " - Clustered stations - "
  $PSQL -f sql/update_stations_clustered.sql
  echo " - Grouped railway lines - "
  $PSQL -f sql/update_railway_line.sql
  echo " - API facility views - "
  $PSQL -f sql/update_api_views.sql
  echo " - Diagnostics views - "
  $PSQL -f sql/update_diagnostics.sql
}

function print_summary() {
  echo " == Database summary == "
  $PSQL -c "select concat(relname, ' (', relkind ,')') as name, pg_size_pretty(pg_table_size(oid)) as size from pg_class where relkind in ('m', 'r', 'i') and relname not like 'pg_%' order by pg_table_size(oid) desc;"
  $PSQL -c "select pg_size_pretty(SUM(pg_table_size(oid))) as size from pg_class where relkind in ('m', 'r', 'i') and relname not like 'pg_%';"
}

case "$1" in
import)

  filter_data
  import_db
  reduce_data
  transform_data
  create_update_functions_views
  print_summary

  ;;

update)

  filter_data
  update_datafile

  ;;

refresh)

  create_update_functions_views
  refresh_materialized_views
  print_summary

  ;;

filter)

  filter_data

  ;;

*)

  echo "Invalid argument '$1'. Supported: import, update, refresh, filter"
  exit 1

  ;;

esac
