local openrailwaymap = require('openrailwaymap')
local tag_functions = require('tags')

-- Table definitions --

-- Note on primary keys:
-- Some tables import a single row per table per OSM object, and only of a single type. In those cases the OSM id is the primary key, and the OSM type is implicit.
-- Some tables import more than a single row per table per OSM object, or of multiple OSM types. In those cases the the OSM ID and type are imported in `osm_id` and `osm_type` columns, and the column `id` is the primary key.
-- See https://osm2pgsql.org/doc/manual.html#unique-ids

local railway_line = osm2pgsql.define_table({
  name = 'railway_line',
  ids = { type = 'way', id_column = 'osm_id' },
  columns = {
    { column = 'id', type = 'text', not_null = true },
    { column = 'way', type = 'linestring', not_null = true },
    { column = 'way_length', type = 'real' },
    { column = 'feature', type = 'text' },
    { column = 'state', type = 'text' },
    { column = 'rank', type = 'integer' },
    { column = 'service', type = 'text' },
    { column = 'usage', type = 'text' },
    { column = 'highspeed', type = 'boolean' },
    { column = 'preserved', type = 'boolean', not_null = true },
    { column = 'layer', type = 'integer' },
    { column = 'ref', type = 'text' },
    { column = 'track_ref', type = 'text' },
    { column = 'name', type = 'text' },
    { column = 'construction', type = 'text' },
    { column = 'tunnel', type = 'boolean' },
    { column = 'bridge', type = 'boolean' },
    { column = 'maxspeed', type = 'real' },
    { column = 'preferred_direction', type = 'text' },
    { column = 'speed_label', type = 'text' },
    { column = 'frequency', type = 'real' },
    { column = 'voltage', type = 'integer' },
    { column = 'maximum_current', type = 'integer' },
    { column = 'electrification_state', type = 'text' },
    { column = 'future_frequency', type = 'real' },
    { column = 'future_voltage', type = 'integer' },
    { column = 'future_maximum_current', type = 'integer' },
    { column = 'gauges', sql_type = 'text[]' },
    { column = 'loading_gauge', type = 'text' },
    { column = 'track_class', type = 'text' },
    { column = 'axle_load', type = 'real' },
    { column = 'metre_load', type = 'real' },
    { column = 'reporting_marks', sql_type = 'text[]' },
    { column = 'train_protection', sql_type = 'text[]' },
    { column = 'train_protection_rank', type = 'smallint' },
    { column = 'train_protection_construction', type = 'text' },
    { column = 'train_protection_construction_rank', type = 'smallint' },
    { column = 'operator', sql_type = 'text[]' },
    { column = 'owner', sql_type = 'text' },
    { column = 'traffic_mode', type = 'text' },
    { column = 'radio', type = 'text' },
    { column = 'rubber_tires', type = 'boolean' },
    { column = 'monorail', type = 'text' },
    { column = 'workrules', sql_type = 'text[]' },
    { column = 'passenger_lines', type = 'integer' },
    { column = 'rack', type = 'text' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
  indexes = {
    { column = 'id', method = 'btree', unique = true },
    { column = 'way', method = 'gist' },
    -- For querying routes with railway lines
    { column = 'osm_id', method = 'btree' },
  },
})

local pois = osm2pgsql.define_table({
  name = 'pois',
  ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
  columns = {
    { column = 'id', type = 'text', not_null = true },
    { column = 'way', type = 'geometry', not_null = true },
    { column = 'center', type = 'point', not_null = true },
    { column = 'feature', type = 'text' },
    { column = 'rank', type = 'integer' },
    { column = 'minzoom', type = 'integer' },
    { column = 'type', type = 'text' },
    { column = 'name', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'operator', type = 'text' },
    { column = 'position', sql_type = 'text[]' },
    { column = 'radio', type = 'text' },
    { column = 'emergency_phone', type = 'text' },
    { column = 'diameter', type = 'text' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
  indexes = {
    { column = 'id', method = 'btree', unique = true },
    { column = 'way', method = 'gist' },
  },
})

local stations = osm2pgsql.define_table({
  name = 'stations',
  ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
  columns = {
    { column = 'id', type = 'text', not_null = true },
    { column = 'way', type = 'geometry', not_null = true },
    { column = 'feature', type = 'text' },
    { column = 'state', type = 'text' },
    { column = 'name', type = 'text' },
    { column = 'station', type = 'text' },
    { column = 'usage', type = 'text' },
    { column = 'name_tags', type = 'hstore' },
    { column = 'map_reference', type = 'text' },
    { column = 'references', type = 'hstore' },
    { column = 'operator', sql_type = 'text[]' },
    { column = 'owner', type = 'text' },
    { column = 'network', sql_type = 'text[]' },
    { column = 'position', sql_type = 'text[]' },
    { column = 'yard_purpose', sql_type = 'text[]' },
    { column = 'yard_hump', type = 'boolean' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
  indexes = {
    { column = 'id', method = 'btree', unique = true },
    { column = 'way', method = 'gist' },
    -- For building linking table between stations and stop areas
    { column = 'osm_type', method = 'btree' },
  },
})

local stop_positions = osm2pgsql.define_table({
  name = 'stop_positions',
  ids = { type = 'node', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'way', type = 'point', not_null = true },
    { column = 'type', type = 'text' },
    { column = 'name', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'local_ref', type = 'text' },
  },
  indexes = {
    { column = 'way', method = 'gist' },
  },
})

local platforms = osm2pgsql.define_table({
  name = 'platforms',
  ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
  columns = {
    { column = 'id', type = 'text', not_null = true },
    { column = 'way', type = 'geometry', not_null = true },
    { column = 'name', type = 'text' },
    { column = 'ref', sql_type = 'text[]' },
    { column = 'height', type = 'real' },
    { column = 'surface', type = 'text' },
    { column = 'elevator', type = 'boolean' },
    { column = 'shelter', type = 'boolean' },
    { column = 'lit', type = 'boolean' },
    { column = 'bin', type = 'boolean' },
    { column = 'bench', type = 'boolean' },
    { column = 'wheelchair', type = 'boolean' },
    { column = 'departures_board', type = 'boolean' },
    { column = 'tactile_paving', type = 'boolean' },
  },
  indexes = {
    { column = 'id', method = 'btree', unique = true },
    { column = 'way', method = 'gist' },
  },
})

local platform_edge = osm2pgsql.define_table({
  name = 'platform_edge',
  ids = { type = 'way', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'way', type = 'linestring', not_null = true },
    { column = 'ref', sql_type = 'text' },
    { column = 'height', type = 'real' },
    { column = 'tactile_paving', type = 'boolean' },
  },
})

local station_entrances = osm2pgsql.define_table({
  name = 'station_entrances',
  ids = { type = 'node', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'way', type = 'point', not_null = true },
    { column = 'name', type = 'text' },
    { column = 'type', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
  indexes = {
    { column = 'way', method = 'gist' },
  },
})

local signal_columns = {
  { column = 'way', type = 'point', not_null = true },
  { column = 'railway', type = 'text' },
  { column = 'ref', type = 'text' },
  { column = 'signal_direction', type = 'text' },
  { column = 'position', sql_type = 'text[]' },
  { column = 'wikidata', type = 'text' },
  { column = 'wikimedia_commons', type = 'text' },
  { column = 'wikimedia_commons_file', type = 'text' },
  { column = 'image', type = 'text' },
  { column = 'mapillary', type = 'text' },
  { column = 'wikipedia', type = 'text' },
  { column = 'note', type = 'text' },
  { column = 'description', type = 'text' },
}
local osm2psql_types = {
  boolean = 'boolean',
  array = 'text',
}
local sql_types = {
  boolean = 'boolean',
  array = 'text[]',
}
for _, tag in ipairs(tag_functions.signal_tags) do
  local definition = {
    column = tag.tag,
    type = (tag.type and osm2psql_types[tag.type] or 'text'),
    sql_type = (tag.type and sql_types[tag.type] or 'text'),
  }
  table.insert(signal_columns, definition)
end
local signals = osm2pgsql.define_table({
  name = 'signals',
  ids = { type = 'node', id_column = 'osm_id', create_index = 'primary_key' },
  columns = signal_columns,
})

local boxes = osm2pgsql.define_table({
  name = 'boxes',
  ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
  columns = {
    { column = 'id', type = 'text', not_null = true },
    { column = 'way', type = 'geometry', not_null = true },
    { column = 'center', type = 'geometry', not_null = true },
    { column = 'way_area', type = 'real' },
    { column = 'feature', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'name', type = 'text' },
    { column = 'operator', type = 'text' },
    { column = 'owner', type = 'text' },
    { column = 'position', sql_type = 'text[]' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
  indexes = {
    { column = 'id', method = 'btree', unique = true },
    { column = 'way', method = 'gist' },
  },
})

local railway_positions = osm2pgsql.define_table({
  name = 'railway_positions',
  ids = { type = 'node', id_column = 'osm_id' },
  columns = {
    { column = 'id', type = 'text', not_null = true },
    { column = 'way', type = 'point', not_null = true },
    { column = 'railway', type = 'text' },
    { column = 'position_numeric', type = 'real' },
    { column = 'position_text', type = 'text', not_null = true },
    { column = 'position_exact', type = 'text' },
    { column = 'type', type = 'text', not_null = true },
    { column = 'zero', type = 'boolean' },
    { column = 'line', type = 'text' },
    { column = 'name', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'operator', type = 'text' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
  indexes = {
    { column = 'id', method = 'btree', unique = true },
    { column = 'way', method = 'gist' },
    { column = 'position_numeric', method = 'btree', where = 'position_numeric IS NOT NULL'
   },
  },
})

local catenary = osm2pgsql.define_table({
  name = 'catenary',
  ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
  columns = {
    { column = 'id', type = 'text', not_null = true },
    { column = 'way', type = 'geometry', not_null = true },
    { column = 'feature', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'transition', type = 'boolean' },
    { column = 'structure', type = 'text' },
    { column = 'supporting', type = 'text' },
    { column = 'attachment', type = 'text' },
    { column = 'tensioning', type = 'text' },
    { column = 'insulator', type = 'text' },
    { column = 'position', sql_type = 'text[]' },
    { column = 'operator', type = 'text' },
    { column = 'owner', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
  indexes = {
    { column = 'id', method = 'btree', unique = true },
    { column = 'way', method = 'gist' },
   },
})

local railway_switches = osm2pgsql.define_table({
  name = 'railway_switches',
  ids = { type = 'node', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'way', type = 'point', not_null = true },
    { column = 'railway', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'type', type = 'text' },
    { column = 'turnout_side', type = 'text' },
    { column = 'local_operated', type = 'boolean' },
    { column = 'resetting', type = 'boolean' },
    { column = 'position', sql_type = 'text[]' },
    { column = 'operator', type = 'text' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
})

local routes = osm2pgsql.define_table({
  name = 'routes',
  ids = { type = 'relation', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'type', sql_type = 'route_type', not_null = true },
    { column = 'from', type = 'text' },
    { column = 'to', type = 'text' },
    { column = 'via', type = 'text' },
    { column = 'name', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'network', type = 'text' },
    { column = 'operator', type = 'text' },
    { column = 'brand', type = 'text' },
    { column = 'color', type = 'text' },
    { column = 'interval', type = 'text' },
    { column = 'opening_hours', type = 'text' },
  },
  indexes = {},
})

local route_line = osm2pgsql.define_table({
  name = 'route_line',
  ids = { type = 'relation', id_column = 'route_id' },
  columns = {
    { column = 'line_id', sql_type = 'int8', not_null = true },
  },
  indexes = {
    { column = 'route_id', method = 'btree' },
    { column = 'line_id', method = 'btree' },
  },
})

local route_stop = osm2pgsql.define_table({
  name = 'route_stop',
  ids = { type = 'relation', id_column = 'route_id' },
  columns = {
    { column = 'stop_id', sql_type = 'int8', not_null = true },
    { column = 'role', sql_type = 'route_stop_type' },
  },
  indexes = {
    { column = 'route_id', method = 'btree' },
    { column = 'stop_id', method = 'btree' },
  },
})

local route_platform = osm2pgsql.define_table({
  name = 'route_platform',
  ids = { type = 'relation', id_column = 'route_id' },
  columns = {
    { column = 'platform_id', type = 'text', not_null = true },
    { column = 'role', sql_type = 'route_platform_type', not_null = true },
  },
  indexes = {
    { column = 'route_id', method = 'btree' },
    { column = 'platform_id', method = 'btree' },
  },
})

local route_master = osm2pgsql.define_table({
  name = 'route_master',
  ids = { type = 'relation', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'type', sql_type = 'route_type', not_null = true },
    { column = 'name', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'operator', type = 'text' },
    { column = 'network', type = 'text' },
    { column = 'color', type = 'text' },
    { column = 'opening_hours', type = 'text' },
    { column = 'interval', type = 'text' },
  },
  indexes = {},
})

local route_master_route = osm2pgsql.define_table({
  name = 'route_master_route',
  ids = { type = 'relation', id_column = 'route_master_id' },
  columns = {
    { column = 'route_id', sql_type = 'int8', not_null = true },
  },
  indexes = {
    { column = 'route_master_id', method = 'btree' },
    { column = 'route_id', method = 'btree' },
  },
})

local route_track = osm2pgsql.define_table({
  name = 'route_track',
  ids = { type = 'relation', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'type', sql_type = 'route_track_type', not_null = true },
    { column = 'name', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'operator', sql_type = 'text[]' },
    { column = 'owner', sql_type = 'text' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
  indexes = {},
})

local route_track_line = osm2pgsql.define_table({
  name = 'route_track_line',
  ids = { type = 'relation', id_column = 'route_track_id' },
  columns = {
    -- May reference multiple (split) railway lines with the same OSM ID
    { column = 'line_osm_id', sql_type = 'int8', not_null = true },
  },
  indexes = {
    { column = 'route_track_id', method = 'btree' },
    { column = 'line_osm_id', method = 'btree' },
  },
})

local stop_areas = osm2pgsql.define_table({
  name = 'stop_areas',
  ids = { type = 'relation', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'node_ref_ids', sql_type = 'int8[]' },
    { column = 'way_ref_ids', sql_type = 'int8[]' },
    { column = 'references', type = 'hstore' },
  },
  indexes = {},
})

local stop_area_route_stops = osm2pgsql.define_table({
  name = 'stop_area_route_stops',
  ids = { type = 'relation', id_column = 'stop_area_id' },
  columns = {
    { column = 'route_stop_id', sql_type = 'int8' },
  },
  indexes = {
    { column = 'stop_area_id', method = 'btree' },
  },
})

local stop_area_platforms = osm2pgsql.define_table({
  name = 'stop_area_platforms',
  ids = { type = 'relation', id_column = 'stop_area_id' },
  columns = {
    { column = 'platform_id', type = 'text', not_null = true },
  },
  indexes = {
    { column = 'stop_area_id', method = 'btree' },
  },
})

local stop_area_groups = osm2pgsql.define_table({
  name = 'stop_area_groups',
  ids = { type = 'relation', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'stop_area_ref_ids', sql_type = 'int8[]' },
  },
  indexes = {
    { column = 'stop_area_ref_ids', method = 'gin' },
  },
})

local landuse = osm2pgsql.define_table({
  name = 'landuse',
  ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
  columns = {
    { column = 'id', type = 'text', not_null = true },
    { column = 'way', type = 'geometry', not_null = true },
  },
  indexes = {
    { column = 'id', method = 'btree', unique = true },
    { column = 'way', method = 'gist' },
  },
})

local substation = osm2pgsql.define_table({
  name = 'substation',
  ids = { type = 'way', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'way', type = 'polygon', not_null = true },
    { column = 'feature', type = 'text' },
    { column = 'ref', type = 'text' },
    { column = 'name', type = 'text' },
    { column = 'location', type = 'text' },
    { column = 'operator', type = 'text' },
    { column = 'owner', type = 'text' },
    { column = 'voltage', sql_type = 'integer[]' },
    { column = 'frequency', sql_type = 'real[]' },
    { column = 'conversion', type = 'text' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
})

local interlocking = osm2pgsql.define_table({
  name = 'interlocking',
  ids = { type = 'relation', id_column = 'osm_id', create_index = 'primary_key' },
  columns = {
    { column = 'feature', type = 'text', not_null = true },
    { column = 'has_facility', type = 'boolean', not_null = true },
    { column = 'name', type = 'text' },
    { column = 'name_tags', type = 'hstore' },
    { column = 'references', type = 'hstore' },
    { column = 'operator', sql_type = 'text[]' },
    { column = 'owner', type = 'text' },
    { column = 'network', sql_type = 'text[]' },
    { column = 'wikidata', type = 'text' },
    { column = 'wikimedia_commons', type = 'text' },
    { column = 'wikimedia_commons_file', type = 'text' },
    { column = 'image', type = 'text' },
    { column = 'mapillary', type = 'text' },
    { column = 'wikipedia', type = 'text' },
    { column = 'note', type = 'text' },
    { column = 'description', type = 'text' },
  },
})

local interlocking_switch = osm2pgsql.define_table({
  name = 'interlocking_switch',
  ids = { type = 'relation', id_column = 'interlocking_id' },
  columns = {
    { column = 'switch_id', sql_type = 'int8', not_null = true },
  },
  indexes = {
    { column = 'interlocking_id', method = 'btree' },
    { column = 'switch_id', method = 'btree' },
  },
})

local interlocking_signal = osm2pgsql.define_table({
  name = 'interlocking_signal',
  ids = { type = 'relation', id_column = 'interlocking_id' },
  columns = {
    { column = 'signal_id', sql_type = 'int8', not_null = true },
  },
  indexes = {
    { column = 'interlocking_id', method = 'btree' },
    { column = 'signal_id', method = 'btree' },
  },
})

local interlocking_signal_box = osm2pgsql.define_table({
  name = 'interlocking_signal_box',
  ids = { type = 'relation', id_column = 'interlocking_id' },
  columns = {
    { column = 'signal_box_id', sql_type = 'text', not_null = true },
  },
  indexes = {
    { column = 'interlocking_id', method = 'btree' },
    { column = 'signal_box_id', method = 'btree' },
  },
})

local interlocking_facility = osm2pgsql.define_table({
  name = 'interlocking_facility',
  ids = { type = 'relation', id_column = 'interlocking_id' },
  columns = {
    { column = 'facility_id', sql_type = 'text', not_null = true },
  },
  indexes = {
    { column = 'interlocking_id', method = 'btree' },
    { column = 'facility_id', method = 'btree' },
  },
})

local interlocking_landuse = osm2pgsql.define_table({
  name = 'interlocking_landuse',
  ids = { type = 'relation', id_column = 'interlocking_id' },
  columns = {
    { column = 'landuse_id', sql_type = 'text', not_null = true },
  },
  indexes = {
    { column = 'interlocking_id', method = 'btree' },
    { column = 'landuse_id', method = 'btree' },
  },
})

local railway_station_values = osm2pgsql.make_check_values_func({'station', 'halt', 'tram_stop', 'service_station', 'yard', 'junction', 'spur_junction', 'crossover', 'site'})
local railway_poi_values = osm2pgsql.make_check_values_func(tag_functions.poi_railway_values)
local railway_signal_values = osm2pgsql.make_check_values_func({'signal', 'buffer_stop', 'derail'})
local railway_position_values = osm2pgsql.make_check_values_func({'milestone', 'level_crossing', 'crossing'})
local railway_switch_values = osm2pgsql.make_check_values_func({'switch', 'railway_crossing'})
local railway_box_values = osm2pgsql.make_check_values_func({'signal_box', 'crossing_box', 'blockpost'})
local railway_entrances_values = osm2pgsql.make_check_values_func({'subway_entrance', 'train_station_entrance'})
local entrance_types = {
  subway_entrance = 'subway',
  train_station_entrance = 'train',
}
local reversed_signal_position = {
  right = 'left',
  left = 'right',
}
function osm2pgsql.process_node(object)
  local tags = object.tags
  local wikimedia_commons, wikimedia_commons_file, image = openrailwaymap.wikimedia_commons_or_image(tags.wikimedia_commons, tags.image)
  local position, position_exact, line_positions = openrailwaymap.find_position_tags(tags)

  if railway_box_values(tags.railway) then
    local point = object:as_point()
    boxes:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = point,
      center = point,
      way_area = 0,
      feature = tags.railway,
      ref = tags['railway:ref'],
      name = tags.name,
      operator = tags.operator,
      owner = tags.owner,
      position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
      wikimedia_commons = wikimedia_commons,
      wikimedia_commons_file = wikimedia_commons_file,
      image = image,
      mapillary = tags.mapillary,
      wikipedia = tags.wikipedia,
      note = tags.note,
      description = tags.description,
    })
  end

  local station_feature, station_state, name = openrailwaymap.railway_feature_and_state(tags, railway_station_values)
  if station_feature then
    for station, _ in pairs(openrailwaymap.station_type(tags)) do
      stations:insert({
        id = string.format("%s-%d-%s", object.type, object.id, station),
        way = object:as_point(),
        feature = station_feature,
        state = station_state,
        name = name,
        station = station,
        usage = tags.usage,
        name_tags = openrailwaymap.name_tags(tags),
        map_reference = tag_functions.map_station_reference(tags),
        references = openrailwaymap.station_references(tags),
        operator = openrailwaymap.split_semicolon_to_sql_array(tags.operator),
        owner = tags.owner,
        network = openrailwaymap.split_semicolon_to_sql_array(tags.network),
        position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
        yard_purpose = openrailwaymap.split_semicolon_to_sql_array(tags['railway:yard:purpose']),
        yard_hump = tags['railway:yard:hump'] == 'yes' or nil,
        wikidata = tags.wikidata,
        wikimedia_commons = wikimedia_commons,
        wikimedia_commons_file = wikimedia_commons_file,
        image = image,
        mapillary = tags.mapillary,
        wikipedia = tags.wikipedia,
        note = tags.note,
        description = tags.description,
      })
    end
  end

  if railway_poi_values(tags.railway) or tags['tourism'] == 'museum' then
    local feature, rank, minzoom, type = tag_functions.poi(tags)
    local center = object:as_point()

    pois:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = center,
      center = center,
      feature = feature,
      rank = rank,
      minzoom = minzoom,
      type = type,
      name = tags.name,
      ref = tags.ref,
      operator = tags.operator,
      position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
      radio = tags['railway:radio'],
      emergency_phone = tags['emergency:phone'],
      diameter = tags.diameter,
      wikidata = tags.wikidata,
      wikimedia_commons = wikimedia_commons,
      wikimedia_commons_file = wikimedia_commons_file,
      image = image,
      mapillary = tags.mapillary,
      wikipedia = tags.wikipedia,
      note = tags.note,
      description = tags.description,
    })
  end

  if tags.public_transport == 'stop_position' and tags.name then
    local type = openrailwaymap.stop_position_type(tags)
    if type then
      stop_positions:insert({
        way = object:as_point(),
        type = type,
        name = tags.name,
        ref = tags.ref,
        local_ref = tags.local_ref,
      })
    end
  end

  if openrailwaymap.is_railway_platform(tags) then
    platforms:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = object:as_point(),
      name = tags.name,
      ref = openrailwaymap.split_semicolon_to_sql_array(tags.ref),
      height = tags.height,
      surface = tags.surface,
      elevator = tags.elevator == 'yes' or nil,
      shelter = tags.shelter == 'yes' or nil,
      lit = tags.lit == 'yes' or nil,
      bin = tags.bin == 'yes' or nil,
      bench = tags.bench == 'yes' or nil,
      wheelchair = tags.wheelchair == 'yes' or nil,
      departures_board = tags.departures_board == 'yes' or nil,
      tactile_paving = tags.tactile_paving == 'yes' or nil,
    })
  end

  if railway_entrances_values(tags.railway) then
    station_entrances:insert({
      way = object:as_point(),
      type = entrance_types[tags.railway],
      ref = tags.ref,
      name = tags.name,
      wikidata = tags.wikidata,
      wikimedia_commons = wikimedia_commons,
      wikimedia_commons_file = wikimedia_commons_file,
      image = image,
      mapillary = tags.mapillary,
      wikipedia = tags.wikipedia,
      note = tags.note,
      description = tags.description,
    })
  end

  if railway_signal_values(tags.railway) then
    local signal = {
      way = object:as_point(),
      railway = tags.railway,
      ref = tags.ref,
      signal_direction = tags['railway:signal:direction'],
      position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
      wikidata = tags.wikidata,
      wikimedia_commons = wikimedia_commons,
      wikimedia_commons_file = wikimedia_commons_file,
      image = image,
      mapillary = tags.mapillary,
      wikipedia = tags.wikipedia,
      note = tags.note,
      description = tags.description,
    }

    for _, tag in ipairs(tag_functions.signal_tags) do
      if tag.type == 'boolean' then
        signal[tag.tag] = tags[tag.tag] == 'yes' or nil
      elseif tag.type == 'array' then
        signal[tag.tag] = openrailwaymap.split_semicolon_to_sql_array(tags[tag.tag])
      else
        signal[tag.tag] = tags[tag.tag]
      end
    end

    -- Special handling for signal position: flip position if reversed signal direction
    if signal.signal_direction == 'backward' and signal["railway:signal:position"] then
      signal["railway:signal:position"] = reversed_signal_position[signal["railway:signal:position"]] or signal["railway:signal:position"]
    end

    signals:insert(signal)
  end

  if railway_position_values(tags.railway) and (position or position_exact) then
    for position_index, position in ipairs(openrailwaymap.parse_railway_positions(position, position_exact, line_positions) or {}) do
      railway_positions:insert({
        id = string.format("%d-%d", object.id, position_index),
        way = object:as_point(),
        railway = tags.railway,
        position_numeric = position.numeric,
        position_text = position.text,
        position_exact = position.exact,
        type = position.type,
        zero = position.zero,
        line = position.line,
        name = tags['name'],
        ref = tags['ref'],
        operator = tags['operator'],
        wikidata = tags.wikidata,
        wikimedia_commons = wikimedia_commons,
        wikimedia_commons_file = wikimedia_commons_file,
        image = image,
        mapillary = tags.mapillary,
        wikipedia = tags.wikipedia,
        note = tags.note,
        description = tags.description,
      })
    end
  end

  if railway_switch_values(tags.railway) then
    railway_switches:insert({
      way = object:as_point(),
      railway = tags.railway,
      ref = tags.ref,
      type = tags['railway:switch'],
      turnout_side = tags['railway:turnout_side'],
      local_operated = tags['railway:local_operated'] == 'yes' or nil,
      resetting = tags['railway:switch:resetting'] == 'yes' or nil,
      position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
      operator = tags.operator,
      wikidata = tags.wikidata,
      wikimedia_commons = wikimedia_commons,
      wikimedia_commons_file = wikimedia_commons_file,
      image = image,
      mapillary = tags.mapillary,
      wikipedia = tags.wikipedia,
      note = tags.note,
      description = tags.description,
    })
  end

  if tags.power == 'catenary_mast' then
    catenary:insert({
      id = string.format("%d-mast", object.id),
      way = object:as_point(),
      ref = tags.ref,
      feature = 'mast',
      transition = tags['location:transition'] == 'yes' or nil,
      structure = tags.structure,
      supporting = tags['catenary_mast:supporting'],
      attachment = tags['catenary_mast:attachment'],
      tensioning = tags.tensioning,
      insulator = tags.insulator,
      position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
      operator = tags.operator,
      owner = tags.owner,
      note = tags.note,
      description = tags.description,
    })
  end
end

local max_segment_length = 10000
local railway_values = osm2pgsql.make_check_values_func({ 'rail', 'tram', 'light_rail', 'subway', 'narrow_gauge',
  'disused', 'abandoned', 'razed', 'construction', 'proposed', 'preserved', 'monorail', 'miniature', 'funicular', 'ferry' })
local electrification_values = osm2pgsql.make_check_values_func({'contact_line', 'yes', 'rail', 'ground-level_power_supply', '4th_rail', 'contact_line;rail', 'rail;contact_line'})
local monorail_values = osm2pgsql.make_check_values_func({'hanging', 'girder', 'rubber_tyres', 'maglev'})
function osm2pgsql.process_way(object)
  local tags = object.tags
  local wikimedia_commons, wikimedia_commons_file, image = openrailwaymap.wikimedia_commons_or_image(tags.wikimedia_commons, tags.image)

  if railway_values(tags.railway) then
    local state, feature, usage, service, state_name, gauge, highspeed, preserved, rank = openrailwaymap.railway_line_state(tags)
    local railway_train_protection, railway_train_protection_rank = tag_functions.train_protection(tags, '')
    local train_protection_construction, train_protection_construction_rank = tag_functions.train_protection(tags, 'construction:')

    local current_electrification_state, voltage, frequency, maximum_current, future_voltage, future_frequency, future_maximum_current = openrailwaymap.electrification_state(tags, electrification_values)

    local tunnel = tags['tunnel'] and tags['tunnel'] ~= 'no' or false
    local bridge = tags['bridge'] and tags['bridge'] ~= 'no' or false
    local name = openrailwaymap.railway_line_name(state_name, tunnel, tags['tunnel:name'], bridge, tags['bridge:name'])

    local oneway_map = {
      ['yes'] = 'forward',
      ['-1'] = 'backward',
      ['no'] = 'both',
      ['alternating'] = 'both',
      ['reversible'] = 'both',
    }
    local preferred_direction = tags['railway:preferred_direction'] or oneway_map[tags['oneway']]
    local dominant_speed, speed_label = openrailwaymap.dominant_speed_label(state, preferred_direction, tags['maxspeed'], tags['maxspeed:forward'], tags['maxspeed:backward'])

    -- Segmentize linestring to optimize tile queries
    local way_index = 0
    for way in object:as_linestring():transform(3857):segmentize(max_segment_length):geometries() do
      railway_line:insert({
        id = string.format("%d-%d", object.id, way_index),
        way = way,
        way_length = way:length(),
        feature = feature,
        state = state,
        service = service,
        usage = usage,
        rank = rank,
        highspeed = highspeed,
        preserved = preserved,
        layer = tags['layer'],
        ref = tags['ref'],
        track_ref = tags['railway:track_ref'],
        name = name,
        public_transport = tags['public_transport'],
        construction = tags['construction'],
        tunnel = tunnel,
        bridge = bridge,
        preferred_direction = preferred_direction,
        maxspeed = dominant_speed,
        speed_label = speed_label,
        electrification_state = current_electrification_state,
        frequency = frequency,
        voltage = voltage,
        maximum_current = maximum_current,
        future_frequency = future_frequency,
        future_voltage = future_voltage,
        future_maximum_current = future_maximum_current,
        gauges = openrailwaymap.split_semicolon_to_sql_array(gauge),
        loading_gauge = tags['loading_gauge'],
        track_class = tags['railway:track_class'],
        axle_load = tags['axle_load'] or (tags['railway:track_class'] and tag_functions.track_class_axle_load[tags['railway:track_class']]),
        metre_load = tags['metre_load'] or (tags['railway:track_class'] and tag_functions.track_class_metre_load[tags['railway:track_class']]),
        reporting_marks = openrailwaymap.split_semicolon_to_sql_array(tags['reporting_marks']),
        train_protection = openrailwaymap.to_sql_array(railway_train_protection),
        train_protection_rank = railway_train_protection_rank,
        train_protection_construction = train_protection_construction and train_protection_construction[1] or nil,
        train_protection_construction_rank = train_protection_construction_rank,
        operator = openrailwaymap.split_semicolon_to_sql_array(tags['operator']),
        owner = tags.owner,
        traffic_mode = tags['railway:traffic_mode'],
        radio = tags['railway:radio'],
        rubber_tires = tags.rubber_tires and tags.rubber_tires ~= 'no' or nil,
        monorail = tags.railway == 'monorail' and monorail_values(tags.monorail) or nil,
        workrules = openrailwaymap.split_semicolon_to_sql_array(tags['workrules']),
        passenger_lines = tags['passenger_lines'],
        rack = tags['rack'] ~= 'no' and tags['rack'] or nil,
        wikidata = tags.wikidata,
        wikimedia_commons = wikimedia_commons,
        wikimedia_commons_file = wikimedia_commons_file,
        image = image,
        mapillary = tags.mapillary,
        wikipedia = tags.wikipedia,
        note = tags.note,
        description = tags.description,
      })

      way_index = way_index + 1
    end
  end

  local station_feature, station_state, name = openrailwaymap.railway_feature_and_state(tags, railway_station_values)
  if station_feature then
    local position, position_exact, line_positions = openrailwaymap.find_position_tags(tags)

    for station, _ in pairs(openrailwaymap.station_type(tags)) do
      stations:insert({
        id = string.format("%s-%d-%s", object.type, object.id, station),
        way = object.is_closed and object:as_polygon() or object:as_linestring(),
        feature = station_feature,
        state = station_state,
        name = name,
        station = station,
        usage = tags.usage,
        name_tags = openrailwaymap.name_tags(tags),
        map_reference = tag_functions.map_station_reference(tags),
        references = openrailwaymap.station_references(tags),
        operator = openrailwaymap.split_semicolon_to_sql_array(tags.operator),
        owner = tags.owner,
        network = openrailwaymap.split_semicolon_to_sql_array(tags.network),
        position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
        yard_purpose = openrailwaymap.split_semicolon_to_sql_array(tags['railway:yard:purpose']),
        yard_hump = tags['railway:yard:hump'] == 'yes' or nil,
        wikidata = tags.wikidata,
        wikimedia_commons = wikimedia_commons,
        wikimedia_commons_file = wikimedia_commons_file,
        image = image,
        mapillary = tags.mapillary,
        wikipedia = tags.wikipedia,
        note = tags.note,
        description = tags.description,
      })
    end
  end

  if openrailwaymap.is_railway_platform(tags) then
    platforms:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = object.is_closed and object:as_polygon() or object:as_linestring(),
      name = tags.name,
      ref = openrailwaymap.split_semicolon_to_sql_array(tags.ref),
      height = tags.height,
      surface = tags.surface,
      elevator = tags.elevator == 'yes' or nil,
      shelter = tags.shelter == 'yes' or nil,
      lit = tags.lit == 'yes' or nil,
      bin = tags.bin == 'yes' or nil,
      bench = tags.bench == 'yes' or nil,
      wheelchair = tags.wheelchair == 'yes' or nil,
      departures_board = tags.departures_board == 'yes' or nil,
      tactile_paving = tags.tactile_paving == 'yes' or nil,
    })
  end

  if railway_box_values(tags.railway) then
    local polygon = object:as_polygon():transform(3857)
    local position, position_exact, line_positions = openrailwaymap.find_position_tags(tags)

    boxes:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = polygon,
      center = polygon:centroid(),
      way_area = polygon:area(),
      feature = tags.railway,
      ref = tags['railway:ref'],
      name = tags.name,
      operator = tags.operator,
      owner = tags.owner,
      position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
      wikidata = tags.wikidata,
      wikimedia_commons = wikimedia_commons,
      wikimedia_commons_file = wikimedia_commons_file,
      image = image,
      mapillary = tags.mapillary,
      wikipedia = tags.wikipedia,
      note = tags.note,
      description = tags.description,
    })
  end

  if railway_poi_values(tags.railway) or tags['tourism'] == 'museum' then
    local feature, rank, minzoom, type = tag_functions.poi(tags)
    local position, position_exact, line_positions = openrailwaymap.find_position_tags(tags)

    local way = object:as_polygon()
    pois:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = way,
      center = way:centroid(),
      feature = feature,
      rank = rank,
      minzoom = minzoom,
      type = type,
      name = tags.name,
      ref = tags.ref,
      operator = tags.operator,
      position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
      radio = tags['railway:radio'],
      emergency_phone = tags['emergency:phone'],
      diameter = tags.diameter,
      wikidata = tags.wikidata,
      wikimedia_commons = wikimedia_commons,
      wikimedia_commons_file = wikimedia_commons_file,
      image = image,
      mapillary = tags.mapillary,
      wikipedia = tags.wikipedia,
      note = tags.note,
      description = tags.description,
    })
  end

  if tags.power == 'catenary_portal' then
    local position, position_exact, line_positions = openrailwaymap.find_position_tags(tags)

    catenary:insert({
      id = string.format("%d-portal", object.id),
      way = object:as_linestring(),
      ref = tags.ref,
      feature = 'portal',
      transition = tags['location:transition'] == 'yes' or nil,
      structure = tags.structure,
      supporting = nil,
      attachment = nil,
      tensioning = tags.tensioning,
      insulator = tags.insulator,
      position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
      operator = tags.operator,
      owner = tags.owner,
      note = tags.note,
      description = tags.description,
    })
  end

  if tags.railway == 'platform_edge' then
    platform_edge:insert({
      way = object:as_linestring(),
      ref = tags.ref,
      height = tags.height,
      tactile_paving = tags.tactile_paving == 'yes' or nil,
    })
  end

  if tags.landuse == 'railway' then
    landuse:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = object:as_polygon(),
    })
  end

  if tags.power == 'substation' and tags.substation == 'traction' then
    local voltages, frequencies, conversion = openrailwaymap.substation_voltage_frequency(tags.voltage, tags.frequency)

    substation:insert({
      way = object:as_polygon(),
      feature = 'traction',
      name = tags.name,
      ref = tags.ref,
      location = tags.location,
      operator = tags.operator,
      owner = tags.owner,
      voltage = openrailwaymap.to_sql_array(voltages),
      frequency = openrailwaymap.to_sql_array(frequencies),
      conversion = conversion,
      wikidata = tags.wikidata,
      wikimedia_commons = wikimedia_commons,
      wikimedia_commons_file = wikimedia_commons_file,
      image = image,
      mapillary = tags.mapillary,
      wikipedia = tags.wikipedia,
      note = tags.note,
      description = tags.description,
    })
  end
end

local route_values = osm2pgsql.make_check_values_func(openrailwaymap.vehicles)
local route_track_values = osm2pgsql.make_check_values_func({'railway', 'tracks'})
local route_stop_relation_roles = osm2pgsql.make_check_values_func({'stop', 'station', 'stop_exit_only', 'stop_entry_only', 'forward_stop', 'backward_stop', 'forward:stop', 'backward:stop', 'stop_position', 'halt'})
local route_stop_values = osm2pgsql.make_check_values_func({'stop_exit_only', 'stop_entry_only'}) -- Values from route_stop_relation_roles indicating special stop positions
local route_platform_relation_roles = osm2pgsql.make_check_values_func({'platform', 'platform_exit_only', 'platform_entry_only', 'forward:platform', 'backward:platform'})
function osm2pgsql.process_relation(object)
  local tags = object.tags
  local wikimedia_commons, wikimedia_commons_file, image = openrailwaymap.wikimedia_commons_or_image(tags.wikimedia_commons, tags.image)

  if openrailwaymap.is_railway_platform(tags) then
    platforms:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = object:as_multipolygon(),
      name = tags.name,
      ref = openrailwaymap.split_semicolon_to_sql_array(tags.ref),
      height = tags.height,
      surface = tags.surface,
      elevator = tags.elevator == 'yes' or nil,
      shelter = tags.shelter == 'yes' or nil,
      lit = tags.lit == 'yes' or nil,
      bin = tags.bin == 'yes' or nil,
      bench = tags.bench == 'yes' or nil,
      wheelchair = tags.wheelchair == 'yes' or nil,
      departures_board = tags.departures_board == 'yes' or nil,
      tactile_paving = tags.tactile_paving == 'yes' or nil,
    })
  end

  if tags.type == 'route' and route_values(tags.route) then
    local has_members = false
    for _, member in ipairs(object.members) do
      if route_stop_relation_roles(member.role) then
        route_stop:insert({
          stop_id = member.ref,
          role = route_stop_values(member.role) or nil,
        })
        has_members = true
      elseif route_platform_relation_roles(member.role) then
        route_platform:insert({
          platform_id = string.format("%s-%d", openrailwaymap.object_types_by_member_type[member.type], member.ref),
          role = member.role,
        })
        has_members = true
      elseif (member.role == nil or member.role == '') and member.type == 'w' then
        route_line:insert({
          line_id = member.ref,
        })
        has_members = true
      end
    end

    if has_members then
      routes:insert({
        type = tags.route,
        from = tags.from,
        to = tags.to,
        via = tags.via,
        name = tags.name,
        ref = tags.ref,
        operator = tags.operator,
        network = tags.network,
        brand = tags.brand,
        color = tags.colour,
        interval = tags.interval,
        opening_hours = tags.opening_hours,
      })
    end
  end

  if tags.type == 'route_master' and route_values(tags.route_master) then
    local has_members = false
    for _, member in ipairs(object.members) do
      if member.type == 'r' then
        route_master_route:insert({
          route_id = member.ref,
        })
        has_members = true
      end
    end

    if has_members then
      route_master:insert({
        type = tags.route_master,
        name = tags.name,
        ref = tags.ref,
        operator = tags.operator,
        network = tags.network,
        color = tags.colour,
        opening_hours = tags.opening_hours,
        interval = tags.interval,
      })
    end
  end

  if tags.type == 'route' and route_track_values(tags.route) then
    local has_members = false
    for _, member in ipairs(object.members) do
      if member.type == 'w' and member.role == '' then
        route_track_line:insert({
          line_osm_id = member.ref,
        })
        has_members = true
      end
    end

    if has_members then
      route_track:insert({
        type = tags.route,
        name = tags.name,
        ref = tags.ref,
        operator = openrailwaymap.split_semicolon_to_sql_array(tags.operator),
        owner = tags.owner,
        wikidata = tags.wikidata,
        wikimedia_commons = wikimedia_commons,
        wikimedia_commons_file = wikimedia_commons_file,
        image = image,
        mapillary = tags.mapillary,
        wikipedia = tags.wikipedia,
        note = tags.note,
        description = tags.description,
      })
    end
  end

  if tags.type == 'public_transport' and tags.public_transport == 'stop_area' then
    local has_members = false
    local has_node_members = false
    local has_way_members = false
    local node_members = {}
    local way_members = {}
    for _, member in ipairs(object.members) do
      if member.role == 'stop' and member.type == 'n' then
        stop_area_route_stops:insert({
          route_stop_id = member.ref,
        })
        has_members = true
      elseif member.role == 'platform' then
        stop_area_platforms:insert({
          platform_id = string.format("%s-%d", openrailwaymap.object_types_by_member_type[member.type], member.ref),
        })
        has_members = true
      elseif member.type == 'n' then
        -- Station has no role defined
        table.insert(node_members, member.ref)
        has_members = true
        has_node_members = true
      elseif member.type == 'w' then
        -- Station has no role defined
        table.insert(way_members, member.ref)
        has_members = true
        has_way_members = true
      end
    end

    if has_members then
      stop_areas:insert({
        node_ref_ids = has_node_members and ('{' .. table.concat(node_members, ',') .. '}') or nil,
        way_ref_ids = has_way_members and ('{' .. table.concat(way_members, ',') .. '}') or nil,
        references = openrailwaymap.station_references(tags),
      })
    end
  end

  if tags.type == 'public_transport' and tags.public_transport == 'stop_area_group' then
    local has_members = false
    local stop_area_members = {}
    for _, member in ipairs(object.members) do
      if member.type == 'r' then
        table.insert(stop_area_members, member.ref)
        has_members = true
      end
    end

    if has_members then
      stop_area_groups:insert({
        stop_area_ref_ids = '{' .. table.concat(stop_area_members, ',') .. '}',
      })
    end
  end

  if tags.landuse == 'railway' then
    landuse:insert({
      id = string.format("%s-%d", object.type, object.id),
      way = object:as_multipolygon(),
    })
  end

  local station_feature, station_state, name = openrailwaymap.railway_feature_and_state(tags, railway_station_values)
  if station_feature and tags.type == 'multipolygon' then
    local position, position_exact, line_positions = openrailwaymap.find_position_tags(tags)

    for station, _ in pairs(openrailwaymap.station_type(tags)) do
      stations:insert({
        id = string.format("%s-%d-%s", object.type, object.id, station),
        way = object:as_multipolygon(),
        feature = station_feature,
        state = station_state,
        name = name,
        station = station,
        usage = tags.usage,
        name_tags = openrailwaymap.name_tags(tags),
        map_reference = tag_functions.map_station_reference(tags),
        references = openrailwaymap.station_references(tags),
        operator = openrailwaymap.split_semicolon_to_sql_array(tags.operator),
        owner = tags.owner,
        network = openrailwaymap.split_semicolon_to_sql_array(tags.network),
        position = openrailwaymap.to_sql_array(openrailwaymap.map(openrailwaymap.parse_railway_positions(position, position_exact, line_positions), openrailwaymap.format_railway_position)),
        yard_purpose = openrailwaymap.split_semicolon_to_sql_array(tags['railway:yard:purpose']),
        yard_hump = tags['railway:yard:hump'] == 'yes' or nil,
        wikidata = tags.wikidata,
        wikimedia_commons = wikimedia_commons,
        wikimedia_commons_file = wikimedia_commons_file,
        image = image,
        mapillary = tags.mapillary,
        wikipedia = tags.wikipedia,
        note = tags.note,
        description = tags.description,
      })
    end
  end

  if tags.type == 'railway' and tags.railway == 'interlocking' then
    local has_members = false
    local has_facility = false
    for _, member in ipairs(object.members) do
      if member.role == 'switch' and member.type == 'n' then
        interlocking_switch:insert({
          switch_id = member.ref,
        })
        has_members = true
      elseif member.role == 'signal' and member.type == 'n' then
        interlocking_signal:insert({
          signal_id = member.ref,
        })
        has_members = true
      elseif member.role == 'facility' and member.type == 'n' then
        interlocking_facility:insert({
          facility_id = string.format("node-%d", member.ref),
        })
        has_members = true
        has_facility = true
      elseif member.role == 'facility' and member.type == 'w' then
        interlocking_facility:insert({
          facility_id = string.format("way-%d", member.ref),
        })
        has_members = true
        has_facility = true
      elseif member.role == 'signal_box' and member.type == 'n' then
        interlocking_signal_box:insert({
          signal_box_id = string.format("node-%d", member.ref),
        })
        has_members = true
      elseif member.role == 'signal_box' and member.type == 'w' then
        interlocking_signal_box:insert({
          signal_box_id = string.format("way-%d", member.ref),
        })
        has_members = true
      elseif member.role == 'landuse' and member.type == 'w' then
        interlocking_landuse:insert({
          landuse_id = string.format("way-%d", member.ref),
        })
        has_members = true
      elseif member.role == 'landuse' and member.type == 'r' then
        interlocking_landuse:insert({
          landuse_id = string.format("relation-%d", member.ref),
        })
        has_members = true
      end
    end

    if has_members then
      interlocking:insert({
        feature = 'interlocking',
        has_facility = has_facility,
        name = tags.name,
        name_tags = openrailwaymap.name_tags(tags),
        references = openrailwaymap.station_references(tags),
        operator = openrailwaymap.split_semicolon_to_sql_array(tags.operator),
        owner = tags.owner,
        network = openrailwaymap.split_semicolon_to_sql_array(tags.network),
        wikidata = tags.wikidata,
        wikimedia_commons = wikimedia_commons,
        wikimedia_commons_file = wikimedia_commons_file,
        image = image,
        mapillary = tags.mapillary,
        wikipedia = tags.wikipedia,
        note = tags.note,
        description = tags.description,
      })
    end
  end
end

function osm2pgsql.process_gen()
  -- Discrete isolation to assign a "local" importance to each station
  osm2pgsql.run_gen('discrete-isolation', {
    name = 'station_importance',
    debug = true,
    src_table = 'stations_with_importance',
    dest_table = 'stations_with_importance',
    geom_column = 'way',
    id_column = 'id',
    importance_column = 'di_importance',
  })
end
