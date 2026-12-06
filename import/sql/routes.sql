-- Post process routes

-- Update routes from master routes

UPDATE routes r SET name = rm.name FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.name IS NULL AND rm.name IS NOT NULL;
UPDATE routes r SET ref = rm.ref FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.ref IS NULL AND rm.ref IS NOT NULL;
UPDATE routes r SET operator = rm.operator FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.operator IS NULL AND rm.operator IS NOT NULL;
UPDATE routes r SET network = rm.network FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.network IS NULL AND rm.network IS NOT NULL;
UPDATE routes r SET color = rm.color FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.color IS NULL AND rm.color IS NOT NULL;
UPDATE routes r SET interval = rm.interval FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.interval IS NULL AND rm.interval IS NOT NULL;
UPDATE routes r SET opening_hours = rm.opening_hours FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.opening_hours IS NULL AND rm.opening_hours IS NOT NULL;

-- Update tracks from railway and tracks routes

UPDATE railway_line l SET name = rt.name FROM route_track_line rtl JOIN route_track rt on rtl.route_track_id = rt.osm_id WHERE l.osm_id = rtl.line_osm_id AND l.name IS NULL AND rt.name IS NOT NULL;
UPDATE railway_line l SET ref = rt.ref FROM route_track_line rtl JOIN route_track rt on rtl.route_track_id = rt.osm_id WHERE l.osm_id = rtl.line_osm_id AND l.ref IS NULL AND rt.ref IS NOT NULL;
UPDATE railway_line l SET operator = rt.operator FROM route_track_line rtl JOIN route_track rt on rtl.route_track_id = rt.osm_id WHERE l.osm_id = rtl.line_osm_id AND l.operator IS NULL AND rt.operator IS NOT NULL;
