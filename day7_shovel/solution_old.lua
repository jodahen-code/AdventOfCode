local utils = require("utils.file")
local inspect = require("inspect")

local groups = require("day7_shovel.instruction_groups_old")

---The coordinate lookup for each symbol needs to be a function
---because the values can't be set statically while parsing the input lines
---One could after building the table for the first time of course extract the
---actual values of each x and y.
---@type table<string, fun(): integer, integer>
local coords = {}
local coords_builder = {}
coords_builder.in_between_right_side_pairs = {}
coords_builder.pattern_handlers = {
	{
		pattern = "(%u+) is at (%d+),(%d+)",
		handler = function(id, x, y)
			---Make one group per "is at" instruction
			---this is a little inefficient because some points
			---might be the same for different id's but it can be neglegted here
			local function get_xy()
				return math.tointeger(x), math.tointeger(y)
			end
			local val = { coord_fn = get_xy, priority = HIGH }

			if not groups.is_name_already_registered(id) then
				groups.new_group(id)
			end

			groups.update_group_value(id, val)
		end,
	},
	{
		pattern = "^(%u+) is ([%+%-]%d+),([%+%-]%d+) from (%u+)$",
		handler = function(id, x_offset, y_offset, from)
			local x_offset = math.tointeger(x_offset)
			local y_offset = math.tointeger(y_offset)

			---The group "id" belongs to has a direct offset to the group "from" belongs to.
      ---If for either, there is no group yet, then a group is made with this relationship as the coord function
      ---If there is a group already, then the coord function will only be replaced if its priority is lower or if it is nil
      ---
			if x_offset ~= 0 or y_offset ~= 0 then
        if not groups.is_name_already_registered(id) then
          groups.new_group(id)
        end
        if not groups.is_name_already_registered(from) then
          groups.new_group(from)
        end

        if groups.get_group_value(id).priority < MID then
        
			end

			---if the offsets are 0 then it is simply an aliasing
			if groups.is_name_already_registered(id) and groups.is_name_already_registered(from) then
				if groups.are_in_same_group(id, from) then
					return
				end

				local merged_val = groups.get_group_value(id).priority > groups.get_group_value(from).priority
						and groups.get_group_value(id)
					or groups.get_group_value(from)

				groups.merge(id, from, merged_val)
			elseif groups.is_name_already_registered(id) then
				groups.add_name_to_group(id, from)
			elseif groups.is_name_already_registered(from) then
				groups.add_name_to_group(from, id)
			else
				groups.new_group(id, from)
			end

			---for id: from + offsets is id pos
			groups.add_group_with_value(id, function()
				local x, y = coords[from]()

				return x + x_offset, y + y_offset
			end)

			---for from, check if from exists otherwise add an entry for it
			---id - offsets is from pos
			if not coords[from] then
				coords[from] = function()
					local x, y = coords[id]()
					return x - x_offset, y - y_offset
				end
			end
		end,
	},
	{
		pattern = "^(%u+) is between (%u+) and (%u+)$",
		handler = function(id, p1, p2)
			if p1 > p2 then
				p1, p2 = p2, p1
			end

			coords_builder.in_between_right_side_pairs[p1] = coords_builder.in_between_right_side_pairs[p1] or {}
			coords_builder.in_between_right_side_pairs[p1][p2] = id

			local function get_main_id_for_pair(p1, p2)
				if p1 > p2 then
					p1, p2 = p2, p1
				end

				return coords_builder.in_between_right_side_pairs[p1]
					and coords_builder.in_between_right_side_pairs[p1][p2]
			end

			--- Here we hanle the case, when the right side
			--- of the "between and" is a pair that already
			--- has an id assigned
			local previous_id = get_main_id_for_pair(p1, p2)
			if previous_id then
				coords[id] = function()
					return coords[previous_id]()
				end
			end

			---for id
			coords[id] = function()
				local x1, y1 = coords[p1]()
				local x2, y2 = coords[p2]()

				local dx, dy = x2 - x1, y2 - y1

				return x1 + dx // 2, y1 + dy // 2
			end

			---for p1. Use 2*vector from p2 to id
			if not coords[p1] then
				coords[p1] = function()
					local x1, y1 = coords[p2]()
					local x2, y2 = coords[id]()

					local dx, dy = x2 - x1, y2 - y1

					return x + 2 * dx, y + 2 * dy
				end
			end

			---for p2. Use 2*vector from p1 to id
			if not coords[p2] then
				coords[p2] = function()
					local x1, y1 = coords[p1]()
					local x2, y2 = coords[id]()

					local dx, dy = x2 - x1, y2 - y1

					return x + 2 * dx, y + 2 * dy
				end
			end
		end,
	},
}

function coords_builder.build_coord(line)
	for _, entry in ipairs(coords_builder.pattern_handlers) do
		local captures = { line:match(entry.pattern) }

		if #captures > 0 then
			entry.handler(table.unpack(captures))
		end
	end
end

local function part1(lines)
	for _, line in ipairs(lines) do
		coords_builder.build_coord(line)
	end

	print(inspect(coords_builder.in_between_right_side_pairs))

	print("SHOVEL", coords["SHOVEL"]())
	print("HM", coords["HMRNCQ"]())
end

local function main()
	local start_time = os.clock()

	-- local lines = utils.read_input_lines("day7_shovel/example.txt")
	local lines = utils.read_input_lines("day7_shovel/input.txt")

	part1(lines)

	local end_time = os.clock()
	print("Execution time:", end_time - start_time, "seconds")
	print("Execution time:", (end_time - start_time) * 1000, "milli seconds")
	print("Execution time:", (end_time - start_time) * 1000000, "micro seconds")
end

main()
