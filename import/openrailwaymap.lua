local tag_functions = require('tags')

local function map(tbl, f)
  if not tbl then
    return nil
  end

  local t = {}
  for k, v in pairs(tbl) do
    t[k] = f(v)
  end

  return t
end

local function strip_prefix(value, prefix)
  if value:find('^' .. prefix) then
    return value:sub(prefix:len() + 1)
  else
    return value
  end
end

-- Convert a speed number from text to integer with unit conversion
local function speed_int(value)
  if not value then
    return nil
  end

  local _, _, match = value:find('^(%d+%.?%d*)$')
  if match then
    return tonumber(match)
  end

  local _, _, match = value:find('^(%d+%.?%d*) ?mph$')
  if match then
    return tonumber(match) * 1.609344
  end

  return nil
end

-- Speed label and dominant speed, taking the preferred direction and forward, backward an non-directional speed into account
local function dominant_speed_label(state, preferred_direction, speed, forward_speed, backward_speed)
  if state == 'abandoned' or state == 'razed' then
    return nil, nil
  elseif (not speed) and (not forward_speed) and (not backward_speed) then
    return nil, nil
  end

  local effective_forward_speed = forward_speed or speed
  local effective_backward_speed = backward_speed or speed

  if effective_forward_speed == effective_backward_speed then
    return speed_int(effective_forward_speed), effective_forward_speed
  elseif preferred_direction == 'forward' then
    return speed_int(effective_forward_speed), (effective_forward_speed or '-') .. ' (' .. (effective_backward_speed or '-') .. ')'
  elseif preferred_direction == 'backward' then
    return speed_int(effective_backward_speed), (effective_backward_speed or '-') .. ' (' .. (effective_forward_speed or '-') .. ')'
  else
    -- Use the maximum of the parsed values for the speed, without preferred direction
    local effective_speed = speed_int(effective_forward_speed)
    if effective_speed then
      local parsed_backward_speed = speed_int(effective_backward_speed)
      if parsed_backward_speed then
        effective_speed = math.max(effective_speed, parsed_backward_speed)
      end
    else
      effective_speed = speed_int(effective_backward_speed)
    end

    return effective_speed, (effective_forward_speed or '-') .. ' / ' .. (effective_backward_speed or '-')
  end
end

-- Protect against unwanted links in the UI
local file_prefix_length = string.len('File:')
local function wikimedia_commons_or_image(wikimedia_commons, image)
    local image_https = (image and image:find('^https://') and image) or nil
    local image_wikimedia_commons_file = (image and image:find('^File:') and image:sub(file_prefix_length + 1)) or nil
    local wikimedia_commons_file = (wikimedia_commons and wikimedia_commons:find('^File:') and wikimedia_commons:sub(file_prefix_length + 1)) or nil
    local wikimedia_commons_not_file = (wikimedia_commons and (not wikimedia_commons:find('^File:')) and wikimedia_commons) or nil

    return wikimedia_commons_not_file, image_wikimedia_commons_file or wikimedia_commons_file, image_https
end

local railway_line_states = {}
-- ordered from lower to higher importance
local line_states = {'razed', 'abandoned', 'disused', 'proposed', 'construction'}
for index, state in ipairs(line_states) do
  railway_line_states[state] = {
    state = state,
    railway = state .. ':railway',
    usage = state .. ':usage',
    service = state .. ':service',
    name = state .. ':name',
    gauge = state .. ':gauge',
    rank = index + 1,
  }
end

local function railway_line_state(tags)
  local preserved = tags['railway:preserved'] == 'yes' or tags['railway'] == 'preserved'
  local railway = tags['railway'] == 'preserved' and 'rail' or (tags['railway'] == 'narrow_gauge' and 'rail' or tags['railway'])
  local usage = tags['usage']
  local service = tags['service']
  local name = tags['name']
  local gauge = tags['gauge'] or (tags['railway'] == 'narrow_gauge' and 'narrow' or nil)
  local highspeed = tags['highspeed'] == 'yes'

  -- map known railway state values to their state values
  local mapped_railway = railway_line_states[railway]
  if mapped_railway then
    return mapped_railway.state,
      tags[mapped_railway.railway] or tags[railway] or 'rail',
      tags[mapped_railway.usage] or usage,
      tags[mapped_railway.service] or service,
      tags[mapped_railway.name] or name,
      tags[mapped_railway.gauge] or gauge,
      highspeed,
      preserved,
      mapped_railway.rank
  else

    local rank = 10
    if usage == 'main' and (not service) and highspeed then rank = 200
    elseif usage == 'main' and (not service) then rank = 110
    elseif usage == 'branch' and (not service) then rank = 100
    elseif (usage == 'main' or usage == 'branch') and service == 'spur' then rank = 98
    elseif (usage == 'main' or usage == 'branch') and service == 'siding' then rank = 97
    elseif (usage == 'main' or usage == 'branch') and service == 'yard' then rank = 96
    elseif (usage == 'main' or usage == 'branch') and service == 'crossover' then rank = 95
    elseif (not usage) and service == 'spur' then rank = 88
    elseif (not usage) and service == 'siding' then rank = 87
    elseif (not usage) and service == 'yard' then rank = 86
    elseif (not usage) and service == 'crossover' then rank = 85
    elseif usage == 'industrial' and (not service) then rank = 75
    elseif usage == 'industrial' and (service == 'siding' or service == 'spur' or service == 'yard' or service == 'crossover') then rank = 74
    elseif (usage == 'tourism' or usage == 'military' or usage == 'test') and (not service) then rank = 55
    elseif (usage == 'tourism' or usage == 'military' or usage == 'test') and (service == 'siding' or service == 'spur' or service == 'yard' or service == 'crossover') then rank = 54
    elseif (not service) then rank = 40
    elseif service == 'spur' then rank = 38
    elseif service == 'siding' then rank = 37
    elseif service == 'yard' then rank = 36
    elseif service == 'crossover' then rank = 35
    end

    return 'present', railway, usage, service, name, gauge, highspeed, preserved, rank
  end
end

local function railway_line_name(name, tunnel, tunnel_name, bridge, bridge_name)
  if tunnel then
    return tunnel_name or name
  elseif bridge then
    return bridge_name or name
  else
    return name
  end
end

local function electrification_state(tags, electrification_values)
  local electrified = tags['electrified']

  if electrification_values(electrified) then
    return 'present', tonumber(tags['voltage']), tonumber(tags['frequency']), tonumber(tags['railway:maximum_current']), nil, nil, nil
  end
  if electrification_values(tags['construction:electrified']) then
    return 'construction', nil, nil, nil, tonumber(tags['construction:voltage']), tonumber(tags['construction:frequency']), tonumber(tags['construction:railway:maximum_current'])
  end
  if electrification_values(tags['proposed:electrified']) then
    return 'proposed', nil, nil, nil, tonumber(tags['proposed:voltage']), tonumber(tags['proposed:frequency']), tonumber(tags['proposed:railway:maximum_current'])
  end

  if electrified == 'no' then
    if electrification_values(tags['deelectrified']) then
        return 'deelectrified', nil, nil, nil, nil, nil, nil
    end
    if electrification_values(tags['abandoned:electrified']) then
        return 'abandoned', nil, nil, nil, nil, nil, nil
    end

    return 'no', nil, nil, nil, nil, nil, nil
  end

  return nil, nil, nil, nil, nil
end

-- Split a value and trim the parts
local function split_semicolon(value)
  if not value then
    return nil
  end

  local items = {}
  local has_items = false
  for part in string.gmatch(value, '[^;]+') do
    local stripped_part = strip_prefix(part, ' ')
    if stripped_part then
      table.insert(items, stripped_part)
      has_items = true
    end
  end

  if has_items then
    return items
  else
    return nil
  end
end

-- Put the items in a table into a raw SQL array string (quoted and comma-delimited)
local function to_sql_array(items)
  if not items then
    return nil
  end

  local result = '{'

  for index, item in ipairs(items) do
    if index > 1 then
      result = result .. ','
    end

    if type(item) == "number" then
      result = result .. tostring(item)
    else
      -- Raw SQL array syntax
      result = result .. "\"" .. item:gsub("\\", "\\\\"):gsub("\"", "\\\"") .. "\""
    end
  end

  return result .. '}'
end

-- Split a value and turn it into a raw SQL array (quoted and comma-delimited)
local function split_semicolon_to_sql_array(value)
  return to_sql_array(split_semicolon(value))
end

local object_types_by_member_type = {
  n = 'node',
  w = 'way',
  r = 'relation',
}

local railway_state_tags = {
  present = {
    railway = 'railway',
    name = nil,
  },
}
-- ordered from higher to lower importance
local states = {'construction', 'proposed', 'disused', 'abandoned', 'preserved', 'razed'}
for _, state in ipairs(states) do
  railway_state_tags[state] = {
    railway = state .. ':railway',
    name = state .. ':name',
  }
end

local function railway_feature_and_state(tags, railway_value_func)
  for state, state_tags in pairs(railway_state_tags) do
    local feature = railway_value_func(tags[state_tags.railway])
    if feature then
      return feature, state, (state_tags.name and tags[state_tags.name]) or tags.name or tags.short_name
    end
  end

  return nil, nil, tags.name or tags.short_name
end

local vehicles = {'train', 'subway', 'light_rail', 'tram', 'monorail', 'funicular', 'miniature'}
local function station_type(tags)
  -- Determine the type of station
  local feature_stations = {}
  local has_entries = false

  if tags.station then
    for station in string.gmatch(tags.station, '[^;]+') do
      feature_stations[station] = true
      has_entries = true
    end
  else
    for _, vehicle in ipairs(vehicles) do
      if tags[vehicle] == 'yes' then
        feature_stations[vehicle] = true
        has_entries = true
      end
    end
  end

  if not has_entries then
    if tags.railway == 'tram_stop' then
      feature_stations['tram'] = true
    else
      feature_stations['train'] = true
    end
  end

  return feature_stations
end

local known_name_tags = {'name', 'alt_name', 'short_name', 'long_name', 'official_name', 'old_name', 'uic_name', 'construction:name', 'proposed:name', 'abandoned:name', 'disused:name', 'preserved:name'}
local function name_tags(tags)
  -- Gather name tags for searching
  local found_name_tags = {}

  for key, value in pairs(tags) do
    for _, name_tag in ipairs(known_name_tags) do
      if key == name_tag or (key:find('^' .. name_tag .. ':') ~= nil) then
        found_name_tags[key] = value
        break
      end
    end
  end

  return found_name_tags
end

local function station_references(tags)
  local found_references = {}
  local has_references = false

  for _, reference in ipairs(tag_functions.station_references) do
    for _, tag in ipairs(reference.tags) do
      if tags[tag] then
        found_references[reference.id] = tags[tag]
        has_references = true
        break
      end
    end
  end

  return has_references and found_references or nil
end

local function position_is_zero(position)
  if position:find('^%-?%d+$') or position:find('^%-?%d*[,/.]0*$') then
    return true
  else
    return false
  end
end

local function parse_railway_position(position, line)
  if not position then
    return nil
  end

  if position:find('^mi:') then
    local stripped_position = position:gsub('^mi: ?', '')
    local position_with_dot = stripped_position:gsub(',', '.')

    return {
      text = stripped_position,
      numeric = tonumber(position_with_dot),
      type = 'mi',
      zero = position_is_zero(stripped_position),
      exact = nil,
      line = line,
    }
  elseif position:find('^pkm:') then
    local stripped_position = position:gsub('^pkm: ?', '')
    local position_with_dot = stripped_position:gsub(',', '.')

    return {
      text = stripped_position,
      numeric = tonumber(position_with_dot),
      type = 'pkm',
      zero = position_is_zero(stripped_position),
      exact = nil,
      line = line,
    }
  else
    local position_with_dot = position:gsub(',', '.')

    return {
      text = position,
      numeric = tonumber(position_with_dot),
      type = 'km',
      zero = position_is_zero(position),
      exact = nil,
      line = line,
    }
  end
end

local function find_position_tags(tags)
  local position, position_exact = tags['railway:position'], tags['railway:position:exact']

  local exact_line_position_prefix = 'railway:position:exact:'
  local exact_line_position_prefix_find = '^' .. exact_line_position_prefix
  local line_positions = {}
  for tag, value in pairs(tags) do
    if tag:find(exact_line_position_prefix_find) then
      line_positions[tag:sub(exact_line_position_prefix:len() + 1)] = value
    end
  end

  return position, position_exact, line_positions
end

local function parse_railway_positions(position, position_exact, line_positions)
  -- Collect positions, from both normal and exact positions, eliminating duplicates
  -- Parsing is ordered from least specific to most specific

  local parsed_positions = {}
  local found_positions = false

  if position then
    for part in string.gmatch(position, '[^;]+') do
      local stripped_part = part:gsub('^ ', '')
      local parsed_position = parse_railway_position(stripped_part, nil)

      if parsed_position then
        table.insert(parsed_positions, parsed_position)
        found_positions = true
      end
    end
  end

  if position_exact then
    for part in string.gmatch(position_exact, '[^;]+') do
      local stripped_part = part:gsub('^ ', '')
      local parsed_position = parse_railway_position(stripped_part, nil)

      if parsed_position then
        local found_existing_position = false

        if found_positions and parsed_position.numeric ~= nil then
          for _, existing_position in ipairs(parsed_positions) do
            -- Verify if the position is close to another position. Note that this matches slightly outside the first decimal's precision.
            if existing_position.numeric ~= nil and math.abs(existing_position.numeric - parsed_position.numeric) < 0.1 then
              existing_position.numeric = parsed_position.numeric
              existing_position.exact = parsed_position.text
              found_existing_position = true
            end
          end
        end

        if not found_existing_position then
          table.insert(parsed_positions, parsed_position)
          found_positions = true
        end
      end
    end
  end

  for line, line_position in pairs(line_positions) do
    local parsed_position = parse_railway_position(line_position, line)

    if parsed_position then
      local found_existing_position = false

      if found_positions and parsed_position.numeric ~= nil then
        for _, existing_position in ipairs(parsed_positions) do
          -- Verify if the position is close to another position. Note that this matches slightly outside the first decimal's precision.
          if existing_position.numeric ~= nil and math.abs(existing_position.numeric - parsed_position.numeric) < 0.1 then
            existing_position.numeric = parsed_position.numeric
            existing_position.exact = parsed_position.text
            existing_position.line = parsed_position.line
            found_existing_position = true
          end
        end
      end

      if not found_existing_position then
        table.insert(parsed_positions, parsed_position)
        found_positions = true
      end
    end
  end

  if found_positions then
    return parsed_positions
  else
    return nil
  end
end

local function format_railway_position(item)
  return item.text .. (item.exact and (' @ ' .. item.exact) or '') .. ' (' .. item.type .. ')' .. (item.line and (' on ' .. item.line) or '')
end

local function is_railway_platform(tags)
  -- Ignore non-railway platforms
  return tags.railway == 'platform'
    or (
      tags.public_transport == 'platform'
      and tags.railway ~= 'platform_edge'
      and (
        tags.train == 'yes'
        or tags.tram == 'yes'
        or tags.subway == 'yes'
        or tags.light_rail == 'yes'
        or tags.monorail == 'yes'
        or tags.funicular == 'yes'
        or tags.miniature == 'yes'
        or not (
          tags.bus == 'yes'
          or tags.trolleybus == 'yes'
          or tags.share_taxi == 'yes'
          or tags.ferry == 'yes'
          or tags.highway == 'platform'
        )
      )
    )
end

local function stop_position_type(tags)
  -- Assumption: a stop position is valid for a single transport modality
  if tags.train == 'yes' then
    return 'train'
  elseif tags.tram == 'yes' then
    return 'tram'
  elseif tags.light_rail == 'yes' then
    return 'light_rail'
  elseif tags.subway == 'yes' then
    return 'subway'
  elseif tags.funicular == 'yes' then
    return 'funicular'
  elseif tags.monorail == 'yes' then
    return 'monorail'
  elseif tags.miniature == 'yes' then
    return 'miniature'
  elseif tags.bus == 'yes' or tags.trolleybus == 'yes' or tags.share_taxi == 'yes' or tags.ferry == 'yes' then
    return nil
  else
    -- Default to train
    return 'train'
  end
end

local function format_voltage_frequency(voltage, frequency)
  local voltage_text = (voltage < 1000 and string.format('%d V', voltage)) or (voltage < 10000 and string.format('%.1f kV', voltage / 1000.0)) or string.format('%.0f kV', voltage / 1000.0)

  if frequency == 0 then
    return string.format("%s =", voltage_text)
  else
    return string.format("%s %.2f Hz", voltage_text, frequency)
  end
end

local function substation_voltage_frequency(voltage, frequency)
  local voltages = map(split_semicolon(voltage), function(it)
    local parsed = tonumber(it)
    if parsed then
      return math.floor(parsed)
    else
      return nil
    end
  end)
  local frequencies = map(split_semicolon(frequency), function(it) return tonumber(it) end)

  if voltages and frequencies and #voltages == 2 and #frequencies == 2 then
    -- conversion between source and destination
    local conversion = string.format('%s ⇒ %s', format_voltage_frequency(voltages[1], frequencies[1]), format_voltage_frequency(voltages[2], frequencies[2]))
    return nil, nil, conversion
  else
    return voltages, frequencies, nil
  end
end

return {
  map = map,
  speed_int = speed_int,
  dominant_speed_label = dominant_speed_label,
  wikimedia_commons_or_image = wikimedia_commons_or_image,
  railway_line_state = railway_line_state,
  railway_line_name = railway_line_name,
  electrification_state = electrification_state,
  split_semicolon = split_semicolon,
  to_sql_array = to_sql_array,
  split_semicolon_to_sql_array = split_semicolon_to_sql_array,
  object_types_by_member_type = object_types_by_member_type,
  railway_feature_and_state = railway_feature_and_state,
  station_type = station_type,
  name_tags = name_tags,
  station_references = station_references,
  position_is_zero = position_is_zero,
  parse_railway_position = parse_railway_position,
  find_position_tags = find_position_tags,
  parse_railway_positions = parse_railway_positions,
  format_railway_position = format_railway_position,
  is_railway_platform = is_railway_platform,
  stop_position_type = stop_position_type,
  format_voltage_frequency = format_voltage_frequency,
  substation_voltage_frequency = substation_voltage_frequency,
  vehicles=vehicles,
}
