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

---parse to a table of ints.
---@param input string # one crate id per line
---@return table<integer, integer> # array of crates
local function parse(input)
	---@type integer[]
	local crate_ids = {}

	for line in input:gmatch("[^\r\n]+") do
		table.insert(crate_ids, tonumber(line))
	end

	return crate_ids
end

---solve the problem with the data
---print the solution
---@param data integer[]
---@return nil
local function part1(data)
	for _, id in pairs(data) do
		print(id)
	end
end


local function main()
	local input = read_input("test_input.txt")
	local data = parse(input)

	part1(data)
end

main()
