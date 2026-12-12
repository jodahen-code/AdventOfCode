-- Advent of Code - Day XX (YYYY)
-- Run: lua solution.lua

--- Read file at path to string
---@param path string
---@return string
local function read_input(path)
	local file = assert(io.open(path, "r"), "could not open " .. path)

	--- @type string
	local content = file:read("*a")
	file:close()
	return content
end

---parse to table of lines
---@param input string # one program per line
---@return string[] # each line is a program for the robot
local function parse(input)
	---@type string[]
	local programs = {}

	for line in input:gmatch("[^\r\n]+") do
		table.insert(programs, line)
	end

	return programs
end

---return the distance between two waypoints
---@param w_start string
---@param w_end string
local function get_waypoint_pair_dist(w_start, w_end)
	-- print(w_start, w_end)
	if w_start == w_end then
		-- print("Distance: ", COLOR_ORDER:len())
		return COLOR_ORDER:len()
	end

	local i = COLOR_ORDER:find(w_start)
	local k = COLOR_ORDER:find(w_end)

	-- print("Distance: ", (k - i) % COLOR_ORDER:len())
	return (k - i) % COLOR_ORDER:len()
end

---get the total distance walked in the program
---@param program string
---@return integer
local function get_total_dist(program)
	local dist = get_waypoint_pair_dist("r", program:sub(1, 1))
	for i = 1, #program - 1 do
		dist = dist + get_waypoint_pair_dist(program:sub(i, i), program:sub(i + 1, i + 1))
	end

	return dist
end

---reorder the commands in this program to get the maximum distance for a robot
---@param program string
---@return integer
local function get_max_dist(program)
	---@type table<string, boolean>
	local color_to_visit = {}
	local set_size = 0

	---@type table<string, integer>
	local color_counts = {}

	-- init all color counts with 0's
	for i = 1, #COLOR_ORDER do
		local c = COLOR_ORDER:sub(i, i)
		color_counts[c] = 0
	end

	-- Count amount of occurance per color
	-- and store which color occurs in color set
	for i = 1, #program do
		local c = program:sub(i, i)
		color_counts[c] = color_counts[c] + 1

		if not color_to_visit[c] then
			color_to_visit[c] = true
			set_size = set_size + 1
		end
	end

	-- -- Debug
	-- print("set: size ", set_size)
	-- for c, is_inside in pairs(color_to_visit) do
	-- 	print(c, is_inside)
	-- end
	--
	-- print("Color counts: ")
	-- for c, count in pairs(color_counts) do
	-- 	print(c, count)
	-- end
	-- -- End Debug

	-- go maximum distance
	-- start with r always

	local dist = 0
	local at = "r"
	local reorder = {}

	---for one color, we go to the same color color_counts[at]-times
	---which is each #COLOR_ORDER
	for i = 1, set_size do
		---We search the next furthest color to go to
		local furthest = 0
		local next
		for c, to_visit in pairs(color_to_visit) do
			local w_pair_dist = get_waypoint_pair_dist(at, c)
			if to_visit and furthest < w_pair_dist then
				furthest = w_pair_dist
				next = c
			end
		end
		at = next
		table.insert(reorder, at:rep(color_counts[at]))
		dist = dist + furthest

		-- we then visit all the same instances of this color because it
		-- is the farthest by default -> #COLOR_ORDER
		-- -1 because for color-count n there are n-1 pairs
		dist = dist + #COLOR_ORDER * (color_counts[at] - 1)
		color_to_visit[at] = false
	end

	print("Reorder: ", table.concat(reorder))
	return dist
end

---solve the problem with the data
---print the solution
---@param data string[]
---@return nil
local function part1(data)
	---make a table of pairs of colors / robot movement instructions
	---for each pair get the distance traveled

	for _, program in ipairs(data) do
		print("Program: ", program)
		local dist = get_total_dist(program)
		print("total distance ", dist)
	end
end

---solve part2 and print solution
---@param data string[]
local function part2(data)
	for _, program in ipairs(data) do
		print("Program: ", program)
		local dist = get_max_dist(program)
		print("maximnum distance: ", dist)
	end
end

COLOR_ORDER = "roygbv"
local function main()
	print("Order: ", COLOR_ORDER)
	local input = read_input("input.txt")
	local data = parse(input)

	part1(data)
	part2(data)
end

main()
