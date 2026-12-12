package.path = package.path .. ";./?.lua;test/?.lua"

local assert = require('assert')

-- Global mock
require('mock_osm2psql')

require('osm2pgsql-openrailwaymap')

-- Routes

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route',
    ['route'] = 'train',
  },
  members = {},
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route',
    ['route'] = 'train',
    ['from'] = 'Driebergen-Zeist',
    ['to'] = 'Uitgeest',
    ['via'] = 'Amsterdam',
    ['name'] = '7400: Driebergen-Zeist - Uitgeest',
    ['ref'] = '7400',
    ['colour'] = 'orange',
    ['operator'] = 'Nederlandse Spoorwegen',
    ['network'] = 'Hoofdnet',
    ['brand'] = 'Sprinter',
    ['interval'] = '1:00:00',
    ['opening_hours'] = '9:00-17:00',
  },
  members = {
    -- stops
    { role = 'stop', ref = 1, type = 'n' },
    { role = 'station', ref = 2, type = 'n' },
    { role = 'stop_exit_only', ref = 3, type = 'n' },
    { role = 'stop_entry_only', ref = 4, type = 'n' },
    { role = 'forward_stop', ref = 5, type = 'n' },
    { role = 'backward_stop', ref = 6, type = 'n' },
    { role = 'forward:stop', ref = 7, type = 'n' },
    { role = 'backward:stop', ref = 8, type = 'n' },
    { role = 'stop_position', ref = 9, type = 'n' },
    { role = 'halt', ref = 10, type = 'n' },

    -- platforms
    { role = 'platform', ref = 11, type = 'n' },
    { role = 'platform_exit_only', ref = 12, type = 'w' },
    { role = 'platform_entry_only', ref = 13, type = 'r' },
    { role = 'forward:platform', ref = 14, type = 'w' },
    { role = 'backward:platform', ref = 15, type = 'w' },

    -- ways
    { ref = 20, type = 'w' },
    { role = '', ref = 21, type = 'w' },

    -- other, ignored
    { role = 'other', ref = 30, type = 'n' },
    { role = 'other', ref = 31, type = 'w' },
    { role = 'other', ref = 32, type = 'r' },
    { ref = 33, type = 'n' },
    { ref = 34, type = 'r' },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  routes = {
    { type = 'train', from = 'Driebergen-Zeist', to = 'Uitgeest', via = 'Amsterdam', name = '7400: Driebergen-Zeist - Uitgeest', ref = '7400', color = 'orange', operator = 'Nederlandse Spoorwegen', network = 'Hoofdnet', brand = 'Sprinter', interval = '1:00:00', opening_hours = '9:00-17:00' },
  },
  route_line = {
    { line_id = 20 },
    { line_id = 21 },
  },
  route_stop = {
    { stop_id = 1 },
    { stop_id = 2 },
    { stop_id = 3, role = 'stop_exit_only' },
    { stop_id = 4, role = 'stop_entry_only' },
    { stop_id = 5 },
    { stop_id = 6 },
    { stop_id = 7 },
    { stop_id = 8 },
    { stop_id = 9 },
    { stop_id = 10 },
  },
  route_platform = {
    { platform_id = 'node-11', role = 'platform' },
    { platform_id = 'way-12', role = 'platform_exit_only' },
    { platform_id = 'relation-13', role = 'platform_entry_only' },
    { platform_id = 'way-14', role = 'forward:platform' },
    { platform_id = 'way-15', role = 'backward:platform' },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route',
    ['route'] = 'subway',
  },
  members = {
    { role = 'stop', ref = 1 },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  routes = {
    { type = 'subway' },
  },
  route_stop = {
    { stop_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route',
    ['route'] = 'tram',
  },
  members = {
    { role = 'stop', ref = 1 },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  routes = {
    { type = 'tram' },
  },
  route_stop = {
    { stop_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route',
    ['route'] = 'light_rail',
  },
  members = {
    { role = 'stop', ref = 1 },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  routes = {
    { type = 'light_rail' },
  },
  route_stop = {
    { stop_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route',
    ['route'] = 'monorail',
  },
  members = {
    { role = 'stop', ref = 1 },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  routes = {
    { type = 'monorail' },
  },
  route_stop = {
    { stop_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route',
    ['route'] = 'funicular',
  },
  members = {
    { role = 'stop', ref = 1 },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  routes = {
    { type = 'funicular' },
  },
  route_stop = {
    { stop_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route',
    ['route'] = 'miniature',
  },
  members = {
    { role = 'stop', ref = 1 },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  routes = {
    { type = 'miniature' },
  },
  route_stop = {
    { stop_id = 1 },
  },
})

-- Route masters

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route_master',
    ['route_master'] = 'train',
  },
  members = {},
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route_master',
    ['route_master'] = 'train',
    ['name'] = '7400: Driebergen-Zeist - Uitgeest',
    ['ref'] = '7400',
    ['colour'] = 'orange',
    ['operator'] = 'Nederlandse Spoorwegen',
    ['network'] = 'Hoofdnet',
    ['interval'] = '1:00:00',
    ['opening_hours'] = '9:00-17:00',
  },
  members = {
    { ref = 1, type = 'n' },
    { ref = 2, type = 'w' },
    { ref = 3, type = 'r' },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  route_master = {
    { type = 'train', name = '7400: Driebergen-Zeist - Uitgeest', ref = '7400', color = 'orange', operator = 'Nederlandse Spoorwegen', network = 'Hoofdnet', interval = '1:00:00', opening_hours = '9:00-17:00' },
  },
  route_master_route = {
    { route_id = 3 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route_master',
    ['route_master'] = 'subway',
  },
  members = {
    { ref = 1, type = 'r' },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  route_master = {
    { type = 'subway' },
  },
  route_master_route = {
    { route_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route_master',
    ['route_master'] = 'tram',
  },
  members = {
    { ref = 1, type = 'r' },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  route_master = {
    { type = 'tram' },
  },
  route_master_route = {
    { route_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route_master',
    ['route_master'] = 'light_rail',
  },
  members = {
    { ref = 1, type = 'r' },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  route_master = {
    { type = 'light_rail' },
  },
  route_master_route = {
    { route_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route_master',
    ['route_master'] = 'monorail',
  },
  members = {
    { ref = 1, type = 'r' },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  route_master = {
    { type = 'monorail' },
  },
  route_master_route = {
    { route_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route_master',
    ['route_master'] = 'funicular',
  },
  members = {
    { ref = 1, type = 'r' },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  route_master = {
    { type = 'funicular' },
  },
  route_master_route = {
    { route_id = 1 },
  },
})

osm2pgsql.process_relation({
  tags = {
    ['type'] = 'route_master',
    ['route_master'] = 'miniature',
  },
  members = {
    { ref = 1, type = 'r' },
  },
})
assert.eq(osm2pgsql.get_and_clear_imported_data(), {
  route_master = {
    { type = 'miniature' },
  },
  route_master_route = {
    { route_id = 1 },
  },
})
