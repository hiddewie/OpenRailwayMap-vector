-- Clustered stations without importance
CREATE MATERIALIZED VIEW IF NOT EXISTS stations_clustered AS
  SELECT
    (MIN(facilities.id)::TEXT || '-' || station || '-' || feature) as id,
    name,
    station,
    map_reference,
    uic_ref,
    feature,
    state,
    CASE
      WHEN bool_or(usage = 'main') then 'main'
      WHEN bool_or(usage = 'branch') then 'branch'
      WHEN bool_or(usage = 'industrial') then 'industrial'
      WHEN bool_or(usage = 'military') then 'military'
      WHEN bool_or(usage = 'tourism') then 'tourism'
      WHEN bool_or(usage = 'miniature') then 'miniature'
      WHEN bool_or(usage = 'test') then 'test'
    END as usage,
    array_agg(facilities.id) as station_ids,
    CASE feature
      WHEN 'yard' THEN ST_PointOnSurface(ST_RemoveRepeatedPoints(ST_Collect(way)))
      ELSE ST_Centroid(ST_ConvexHull(ST_RemoveRepeatedPoints(ST_Collect(way))))
    END as center,
    CASE feature
      WHEN 'yard' THEN ST_Buffer(ST_RemoveRepeatedPoints(ST_Collect(way)), 10)
      ELSE ST_Buffer(ST_ConvexHull(ST_RemoveRepeatedPoints(ST_Collect(way))), 50)
    END as buffered,
    ST_NumGeometries(ST_RemoveRepeatedPoints(ST_Collect(way))) as count
  FROM (
    SELECT
      *,
      ST_ClusterDBSCAN(way, 400, 1) OVER (PARTITION BY name, station, map_reference, uic_ref, feature, state) AS cluster_id
    FROM (
      SELECT
        st_collect(any_value(s.way), st_collect(distinct q.way)) as way,
        name,
        station,
        usage,
        map_reference,
        s."references"->'uic' as uic_ref,
        feature,
        state,
        id
      FROM stations s
      LEFT JOIN stations_stop_areas ssa
        ON ssa.station_id = s.id
      LEFT JOIN stop_areas sa
        ON ssa.stop_area_osm_id = sa.osm_id
      left join (
        select
          sa.osm_id as stop_area_id,
          se.way
        from stop_areas sa
        join stop_area_entrances sae
          on sae.stop_area_osm_id = sa.osm_id
        join station_entrances se
          on se.osm_id = sae.entrance_osm_id

        union all

        select
          sa.osm_id as stop_area_id,
          pl.way
        from stop_areas sa
        join stop_area_platforms sap
          on sap.stop_area_id = sa.osm_id
        join platforms pl
          on pl.id = sap.platform_id
      ) q on q.stop_area_id = sa.osm_id
      group by name, station, usage, map_reference, uic_ref, feature, state, id
    ) stations_with_entrances
  ) AS facilities
  GROUP BY cluster_id, name, station, map_reference, uic_ref, feature, state;

CREATE INDEX IF NOT EXISTS stations_clustered_station_ids
  ON stations_clustered
    USING gin(station_ids);

-- Final table with station nodes and the number of route relations
-- needs about 3 to 4 minutes for whole Germany
-- or about 20 to 30 minutes for the whole planet
CREATE MATERIALIZED VIEW IF NOT EXISTS grouped_stations_with_importance AS
  SELECT
    -- Aggregated station columns
    array_agg(DISTINCT clustered.station_id ORDER BY clustered.station_id) as station_ids,
    nullif(hstore_agg(name_tags), ''::hstore) as name_tags,
    nullif(hs_concat(coalesce(hstore_agg(sa."references"), ''::hstore), coalesce(hstore_agg(s."references"), ''::hstore)), ''::hstore) as "references",
    array_agg(s.osm_id ORDER BY s.osm_id) as osm_ids,
    array_agg(osm_type ORDER BY s.osm_id) as osm_types,
    nullif(array_remove(string_to_array(array_to_string(array_agg(DISTINCT array_to_string(s.operator, U&'\001E')), U&'\001E'), U&'\001E'), null), '{}'::text[]) as operator,
    nullif(array_remove(array_agg(DISTINCT s.owner), null), '{}'::text[]) as owner,
    nullif(array_remove(string_to_array(array_to_string(array_agg(DISTINCT array_to_string(s.network, U&'\001E')), U&'\001E'), U&'\001E'), null), '{}'::text[]) as network,
    nullif(array_remove(string_to_array(array_to_string(array_agg(DISTINCT array_to_string(s.position, U&'\001E')), U&'\001E'), U&'\001E'), null), '{}'::text[]) as position,
    nullif(array_remove(array_agg(DISTINCT s.wikidata ORDER BY s.wikidata), null), '{}'::text[]) as wikidata,
    nullif(array_remove(array_agg(DISTINCT s.wikimedia_commons ORDER BY s.wikimedia_commons), null), '{}'::text[]) as wikimedia_commons,
    nullif(array_remove(array_agg(DISTINCT s.wikimedia_commons_file ORDER BY s.wikimedia_commons_file), null), '{}'::text[]) as wikimedia_commons_file,
    nullif(array_remove(array_agg(DISTINCT s.wikipedia ORDER BY s.wikipedia), null), '{}'::text[]) as wikipedia,
    nullif(array_remove(array_agg(DISTINCT s.image ORDER BY s.image), null), '{}'::text[]) as image,
    nullif(array_remove(array_agg(DISTINCT s.mapillary ORDER BY s.mapillary), null), '{}'::text[]) as mapillary,
    nullif(array_remove(array_agg(DISTINCT s.note ORDER BY s.note), null), '{}'::text[]) as note,
    nullif(array_remove(array_agg(DISTINCT s.description ORDER BY s.description), null), '{}'::text[]) as description,
    nullif(array_remove(string_to_array(array_to_string(array_agg(DISTINCT array_to_string(s.yard_purpose, U&'\001E')), U&'\001E'), U&'\001E'), null), '{}'::text[]) as yard_purpose,
    bool_or(s.yard_hump) as yard_hump,
    -- Routes
    nullif(array_remove(string_to_array(array_to_string(array_agg(DISTINCT array_to_string(sr.route_ids, U&'\001E')), U&'\001E'), U&'\001E'), null)::bigint[], '{}'::bigint[]) as route_ids,
    -- Aggregated importance
    max(si.importance) as importance,
    max(si.discr_iso) as discr_iso,
    -- Re-grouped clustered stations columns
    clustered.id as id,
    any_value(clustered.center) as center,
    any_value(clustered.buffered) as buffered,
    any_value(clustered.name) as name,
    any_value(clustered.station) as station,
    any_value(clustered.usage) as usage,
    any_value(clustered.map_reference) as map_reference,
    any_value(clustered.uic_ref) as uic_ref,
    any_value(clustered.feature) as feature,
    any_value(clustered.state) as state,
    any_value(clustered.count) as count
  FROM (
    SELECT
      id,
      UNNEST(sc.station_ids) as station_id,
      name, station, usage, map_reference, uic_ref, feature, state, station_ids, center, buffered, count
    FROM stations_clustered sc
  ) clustered
  JOIN stations s
    ON clustered.station_id = s.id
  JOIN stations_with_importance si
    ON clustered.station_id = si.station_id
  LEFT JOIN (
    SELECT
      id,
      array_agg(DISTINCT route_id ORDER BY route_id) as route_ids
    FROM (
      select
        id,
        unnest(route_ids) as route_id
      from station_nodes_platforms_rel_count

      UNION

      select
        id,
        unnest(route_ids) as route_id
      from station_nodes_stop_positions_rel_count
    ) station_routes_multiple
    GROUP BY id
  ) sr
    ON clustered.station_id = sr.id
  LEFT JOIN stations_stop_areas ssa
    ON ssa.station_id = s.id
  LEFT JOIN stop_areas sa
    ON ssa.stop_area_osm_id = sa.osm_id
  GROUP BY clustered.id;

CREATE INDEX IF NOT EXISTS grouped_stations_with_importance_buffered_index
  ON grouped_stations_with_importance
    USING GIST(buffered);

CREATE INDEX IF NOT EXISTS grouped_stations_with_importance_station_index
  ON grouped_stations_with_importance
    USING GIN(station_ids);

CREATE UNIQUE INDEX IF NOT EXISTS grouped_stations_with_importance_id
  ON grouped_stations_with_importance
    USING BTREE(id);

CLUSTER grouped_stations_with_importance
  USING grouped_stations_with_importance_buffered_index;

CREATE MATERIALIZED VIEW IF NOT EXISTS stop_area_groups_buffered AS
  SELECT
    sag.osm_id,
    ST_Buffer(ST_ConvexHull(ST_RemoveRepeatedPoints(ST_Collect(gs.buffered))), 20) as way
  FROM stop_area_groups sag
  JOIN stop_areas sa
    ON ARRAY[sa.osm_id] <@ sag.stop_area_ref_ids
  JOIN stations_stop_areas ssa
     ON ssa.stop_area_osm_id = sa.osm_id
  JOIN stations s
    ON ssa.station_id = s.id
  JOIN grouped_stations_with_importance gs
    ON ARRAY[s.id] <@ gs.station_ids
  GROUP BY sag.osm_id
  -- Only use station area groups that have more than one station area
  HAVING COUNT(distinct sa.osm_id) > 1;

CREATE INDEX IF NOT EXISTS stop_area_groups_buffered_index
  ON stop_area_groups_buffered
    USING GIST(way);

CLUSTER stop_area_groups_buffered
  USING stop_area_groups_buffered_index;

CREATE MATERIALIZED VIEW IF NOT EXISTS interlocking_buffered AS
  SELECT
    interlocking_id as id,
    CASE
      WHEN bool_or(landuse) THEN ST_PointOnSurface(ST_RemoveRepeatedPoints(ST_Collect(way)))
      ELSE ST_Centroid(ST_ConvexHull(ST_RemoveRepeatedPoints(ST_Collect(way))))
    END as center,
    CASE
      WHEN bool_or(landuse) THEN ST_Buffer(ST_RemoveRepeatedPoints(ST_Collect(way)), 10)
      ELSE ST_Buffer(ST_ConvexHull(ST_RemoveRepeatedPoints(ST_Collect(way))), 20)
    END as buffered
  FROM (
    SELECT
      interlocking_id,
      s.way,
      false as landuse,
      false as facility
    FROM interlocking_switch "is"
    JOIN railway_switches s
      ON "is".switch_id = s.osm_id

    UNION ALL

    SELECT
      interlocking_id,
    l.way,
      true as landuse,
      false as facility
    FROM interlocking_landuse il
    JOIN landuse l
      ON il.landuse_id = l.id

    UNION ALL

    SELECT
      interlocking_id,
      s.way,
      false as landuse,
      false as facility
    FROM interlocking_signal "is"
    JOIN signals s
      ON "is".signal_id = s.osm_id

    UNION ALL

    SELECT
      interlocking_id,
      b.way,
      false as landuse,
      false as facility
    FROM interlocking_signal_box isb
    JOIN boxes b
      ON isb.signal_box_id = b.id
  ) elements
  GROUP BY elements.interlocking_id;

CREATE INDEX IF NOT EXISTS interlocking_buffered_index
  ON interlocking_buffered
    USING GIST(buffered);

CREATE UNIQUE INDEX IF NOT EXISTS interlocking_id_index
  ON interlocking_buffered
    USING BTREE(id);

CLUSTER interlocking_buffered
  USING interlocking_buffered_index;

CREATE MATERIALIZED VIEW IF NOT EXISTS level_crossings_grouped AS
  WITH clusters AS (
    SELECT
      id,
      ST_ClusterDBSCAN(way, 150, 1) OVER (PARTITION BY ref, feature) AS cluster_id,
      way,
      ref,
      feature
    FROM pois
    WHERE type = 'level_crossing'
      AND ref IS NOT NULL

    UNION ALL

    SELECT
      id,
      ST_ClusterDBSCAN(way, 25, 1) OVER (PARTITION BY feature) AS cluster_id,
      way,
      ref,
      feature
    FROM pois
    WHERE type = 'level_crossing'
      AND ref IS NULL
  )
  SELECT
    MIN(id) as id,
    array_agg(id) as level_crossing_ids,
    ST_Buffer(ST_ConvexHull(ST_RemoveRepeatedPoints(ST_Collect(way))), 10) AS buffered,
    ST_Centroid(ST_Buffer(ST_ConvexHull(ST_RemoveRepeatedPoints(ST_Collect(way))), 10)) as center,
    COUNT(id) as count,
    ref,
    feature
  FROM clusters
  -- Cluster IDs can be duplicated between null and non-null references, but grouping by ref distinguishes the groups
  GROUP BY cluster_id, ref, feature;

CREATE INDEX IF NOT EXISTS level_crossings_buffered_index
  ON level_crossings_grouped
    USING GIST(buffered);

CREATE UNIQUE INDEX IF NOT EXISTS level_crossings_id_index
  ON level_crossings_grouped
    USING BTREE(id);

CLUSTER level_crossings_grouped
  USING level_crossings_buffered_index;
