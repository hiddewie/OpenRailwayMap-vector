# Hmoe page
GET {{base_url}}/
HTTP 200
Content-Type: text/html
[Asserts]
body contains "<title>OpenRailwayMap</title>"

# News
GET {{base_url}}/news.html
HTTP 200
Content-Type: text/html
[Asserts]
body contains "<em class=\"flex-fill\">April 2025</em>"
header "X-Content-Hash" matches "^[0-9a-f]{40}$"

# Manifest
GET {{base_url}}/manifest.json
HTTP 200
Content-Type: application/json

# Proxy to tiles
GET {{base_url}}/railway_line_high,railway_text_km
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/standard_railway_text_stations_low
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/standard_railway_text_stations_med
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/standard_railway_text_stations,standard_railway_grouped_stations,standard_railway_grouped_station_areas,standard_station_entrances,standard_railway_stop_positions,standard_interlocking,standard_interlocking_text
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/railway_signals
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/signals_signal_boxes
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/electrification_catenary
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/electrification_substation
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/points_of_interest,points_of_interest_areas,level_crossings_grouped,level_crossings_grouped_buffered
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

# (local URLs)
GET {{base_url}}/railway_signals/14/8803/5371
Referer: http://localhost:8000
HTTP 200
Content-Type: application/x-protobuf

GET {{base_url}}/railway_signals/18/140807/85974
Referer: http://localhost:8000
HTTP 204

# Proxy with invalid referrer is blocked
GET {{base_url}}/railway_line_high,railway_text_km
Referer: https://somethingelse.com
HTTP 403

# Proxy to API, cannot proxy
GET {{base_url}}/api/test
HTTP 404

# Proxy to sprites
GET {{base_url}}/sprite/symbols.json
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/sprite/symbols@2x.json
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/sprite/symbols.png
Referer: http://localhost:8000
HTTP 200
Content-Type: image/png

GET {{base_url}}/sprite/symbols@2x.png
Referer: http://localhost:8000
HTTP 200
Content-Type: image/png

# Proxy to SDF sprites
GET {{base_url}}/sdf_sprite/symbols.json
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

GET {{base_url}}/sdf_sprite/symbols@2x.json
Referer: http://localhost:8000
HTTP 200
Content-Type: application/json

# Proxy to SDF sprites
GET {{base_url}}/sdf_sprite/symbols.png
Referer: http://localhost:8000
HTTP 200
Content-Type: image/png

GET {{base_url}}/sdf_sprite/symbols@2x.png
Referer: http://localhost:8000
HTTP 200
Content-Type: image/png

# JOSM preset
GET {{base_url}}/preset.zip
HTTP 200
Content-Type: application/zip

# Taginfo
GET {{base_url}}/taginfo.json
HTTP 200
Content-Type: application/json
[Asserts]
jsonpath "$.data_format" == 1
jsonpath "$.data_url" == "https://openrailwaymap.app/taginfo.json"
jsonpath "$.project.name" == "OpenRailwayMap-vector"
jsonpath "$.tags[*].key" includes "name"
jsonpath "$.tags[*].key" includes "railway"
jsonpath "$.tags[*].key" includes "operator"
jsonpath "$.tags[*].description" includes "[Operator] [AM] Южно-Кавказская железная дорога"
jsonpath "$.tags[*].key" includes "railway:signal:slope:caption"

# Style
GET {{base_url}}/style.json
HTTP 200
Content-Type: application/json
[Asserts]
jsonpath "$.version" == 8
jsonpath "$.name" == "OpenRailwayMap"

# Legend data
GET {{base_url}}/legend.json
HTTP 200
Content-Type: application/json

# Web fonts
GET {{base_url}}/font/FiraCode-Bold.ttf
HTTP 200

GET {{base_url}}/font/NotoSans-Bold.ttf
HTTP 200

GET {{base_url}}/font/NotoSans-Regular.ttf
HTTP 200

GET {{base_url}}/font/NotoSans-Italic.ttf
HTTP 200

GET {{base_url}}/robots.txt
HTTP 200
