class RouteAPI:
    def __init__(self, database):
        self.database = database

    async def __call__(self, osm_id):
        sql_query = """
            SELECT jsonb_build_object(
                'type', 'Feature',
                'id', osm_id,
                'geometry', ST_AsGeoJSON(ST_Transform(way, 4326))::jsonb,
                'properties', to_jsonb(row) - 'way'
            ) as data
            FROM (
                SELECT
                    r.osm_id as osm_id,
                    ST_LineMerge(st_collect(l.way)) as way,
                    any_value(COALESCE(r.name, r.ref)) as label
                from routes r
                join route_line rl
                    on rl.route_id = r.osm_id
                join railway_line l
                    on rl.line_id = l.osm_id
                where r.osm_id = $1
                group by r.osm_id
            ) row;
        """

        async with self.database.acquire() as connection:
            statement = await connection.prepare(sql_query)
            async with connection.transaction():
                async for record in statement.cursor(osm_id):
                    return record['data']

        return None
