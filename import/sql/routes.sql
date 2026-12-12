-- Update routes from master routes

UPDATE routes r SET name = rm.name FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.name IS NULL AND rm.name IS NOT NULL;
UPDATE routes r SET ref = rm.ref FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.ref IS NULL AND rm.ref IS NOT NULL;
UPDATE routes r SET operator = rm.operator FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.operator IS NULL AND rm.operator IS NOT NULL;
UPDATE routes r SET network = rm.network FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.network IS NULL AND rm.network IS NOT NULL;
UPDATE routes r SET color = rm.color FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.color IS NULL AND rm.color IS NOT NULL;
UPDATE routes r SET interval = rm.interval FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.interval IS NULL AND rm.interval IS NOT NULL;
UPDATE routes r SET opening_hours = rm.opening_hours FROM route_master_route rmr JOIN route_master rm ON rm.osm_id = rmr.route_master_id WHERE r.osm_id = rmr.route_id AND r.opening_hours IS NULL AND rm.opening_hours IS NOT NULL;
