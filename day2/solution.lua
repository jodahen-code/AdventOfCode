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
---@return string[]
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

COLOR_ORDER = "roygbv"
local function main()
	print("Order: ", COLOR_ORDER)
	local input = read_input("input.txt")
	local data = parse(input)

	part1(data)
end

main()
