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
	---naive solution is O(n) iterate through all and keep track of top three
	---so a table with amount, and which ids have that amount

	---@type { id: integer, count: integer}[]
	local id_count_list = {}

	---@type table<integer,integer>
	local id_count_map = {}

	--- build the id count map
	for _, id in pairs(data) do
		-- if id not in id amount_table. Insert with value 0
		-- if inside then increment value by one
		id_count_map[id] = (id_count_map[id] or 0) + 1
	end

	---copy pairs in id count map as elements into a list
	for id, count in pairs(id_count_map) do
		table.insert(id_count_list, { id = id, count = count })
	end

	-- at the end sort table by value ant take top 3
	table.sort(id_count_list, function(a, b)
		return a.count > b.count
	end)

	for i, el in ipairs(id_count_list) do
		print(el.id, ": ", el.count)
	end


  local mult = 1
  print("Top three are:")
  for i = 1,3 do
    print(id_count_list[i].id, " count: ", id_count_list[i].count)
    mult = mult * id_count_list[i].id
  end

  print("Mult yields: ", mult)
end


---solve the problem with the data
---print the solution
---@param data integer[]
---@return nil
local function part2(data)
	---naive solution is O(n) iterate through all and keep track of top three
	---so a table with amount, and which ids have that amount

	---@type { id: integer, count: integer}[]
	local id_count_list = {}

	---@type table<integer,integer>
	local id_count_map = {}

	--- build the id count map
	for _, id in pairs(data) do
		-- if id not in id amount_table. Insert with value 0
		-- if inside then increment value by one
		id_count_map[id] = (id_count_map[id] or 0) + 1
	end

	---copy pairs in id count map as elements into a list
	for id, count in pairs(id_count_map) do
		table.insert(id_count_list, { id = id, count = count })
	end

	-- at the end sort table by value ant take top 3
	table.sort(id_count_list, function(a, b)
		return a.count < b.count
	end)

	for _, el in ipairs(id_count_list) do
		print(el.id, ": ", el.count)
	end


  local mult = 1
  print("Least three are:")
  for i = 1,3 do
    print(id_count_list[i].id, " count: ", id_count_list[i].count)
    mult = mult * id_count_list[i].id
  end

  print("Mult yields: ", mult)
end


local function main()
	local input = read_input("input.txt")
	local data = parse(input)

	part1(data)
  part2(data)
end

main()
