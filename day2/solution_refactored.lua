-- Advent of Code - Day 2 (2026)
-- Run: lua solution.lua

local COLOR_ORDER = "roygbv"
local COLOR_LEN = #COLOR_ORDER

-- Build index lookup table once: {r=1, o=2, g=3, ...}
local COLOR_INDEX = {}
for i = 1, COLOR_LEN do
	COLOR_INDEX[COLOR_ORDER:sub(i, i)] = i
end

--- Read file at path to string
---@param path string
---@return string
local function read_input(path)
	local file = assert(io.open(path, "r"), "could not open " .. path)
	local content = file:read("*a")
	file:close()
	return content
end

--- Parse input to table of lines
---@param input string
---@return string[]
local function parse(input)
	local programs = {}
	for line in input:gmatch("[^\r\n]+") do
		table.insert(programs, line)
	end
	return programs
end

--- Return distance between two waypoints (circular)
---@param from string
---@param to string
---@return integer
local function waypoint_dist(from, to)
	if from == to then
		return COLOR_LEN
	end
	local diff = COLOR_INDEX[to] - COLOR_INDEX[from]
	return diff > 0 and diff or COLOR_LEN + diff
end

--- Get total distance for a program in original order
---@param program string
---@return integer
local function get_total_dist(program)
	local dist = waypoint_dist("r", program:sub(1, 1))
	for i = 1, #program - 1 do
		dist = dist + waypoint_dist(program:sub(i, i), program:sub(i + 1, i + 1))
	end
	return dist
end

--- Count colors in program
---@param program string
---@return table<string,integer> color_counts
---@return string[] colors_present
local function count_colors(program)
	local counts = {}
	local present = {}

	for i = 1, #program do
		local c = program:sub(i, i)
		counts[c] = (counts[c] or 0) + 1
		if counts[c] == 1 then
			table.insert(present, c)
		end
	end

	return counts, present
end

--- Get maximum possible distance by reordering optimally
---@param program string
---@return integer
local function get_max_dist(program)
	local counts, present = count_colors(program)

	-- Greedy: always go to the farthest unvisited color
	local dist = 0
	local at = "r"

	-- Sort present colors by distance from current position (descending)
	-- This gives us the optimal visiting order
	table.sort(present, function(a, b)
		return waypoint_dist(at, a) > waypoint_dist(at, b)
	end)

	for _, color in ipairs(present) do
		dist = dist + waypoint_dist(at, color)
		dist = dist + COLOR_LEN * (counts[color] - 1)
		at = color
	end

	-- Show reordered program for debugging
	local reorder = {}
	for _, color in ipairs(present) do
		table.insert(reorder, color:rep(counts[color]))
	end
	print("Reorder:", table.concat(reorder))

	return dist
end

--- Solve part 1
---@param data string[]
local function part1(data)
	for _, program in ipairs(data) do
		print("Program:", program)
		print("total distance:", get_total_dist(program))
	end
end

--- Solve part 2
---@param data string[]
local function part2(data)
	for _, program in ipairs(data) do
		print("Program:", program)
		print("maximum distance:", get_max_dist(program))
	end
end

local function main()
	print("Order:", COLOR_ORDER)
	local input = read_input("input.txt")
	local data = parse(input)

	part1(data)
	part2(data)
end

main()
