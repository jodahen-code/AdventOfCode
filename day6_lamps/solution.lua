---1. Read input as table of number to numbers. Save count of different numbers
---2. find corners and edges in table via neighbour count
---3. take one corner as start
---4. find both edges connected to that corner. And label the directions differently
---5. for each direction sqrt(count numbers) / 2 steps and continue labeling
---6. move in by one and label inner directions
---7. repeat, until hit searched label.
---
---For example labeling could be coordinates x and y with the corner starting at 0,0
---first edge to that corner gets 1,0   the other gets 0,1
---subsequent edges get  x,0  and 0,y   accordingly
---x and y always go only until the middle which for n lamps is at sqrt(n)/2
---
---For example 5 by 5:   25 lamps.  sqrt(25)/2 = 5/2 = 2.5 floor 2. So at x=2, y=2

local utils = require("utils.file")
local inspect = require("inspect")

local lamp_map = {}

local function merge(a, b)
	for k, v in pairs(b) do
		a[k] = v
	end
	return a
end

local function is_edge(lampId)
	return #lamp_map[lampId] == 3
end

local function is_corner(lampId)
	return #lamp_map[lampId] == 2
end

---parse lines to lamp map
---@param lines string[]
local function build_lamp_map_from_lines(lines)
	for _, line in ipairs(lines) do
		---@type string, string
		local head, tail = line:match("^(%d+)-(.+)$")
		assert(head and tail, "Invalid line: " .. line)

		local lampId = math.tointeger(head)
		assert(lampId, "head couldn't be interpreted as integer head=", head)

		lamp_map[lampId] = lamp_map[lampId] or {}

		for other in tail:gmatch("%d+") do
			local otherId = math.tointeger(other)
			assert(otherId, "otherId couldn't be interpreted as integer otherId=", otherId)
			table.insert(lamp_map[lampId], otherId)

			lamp_map[otherId] = lamp_map[otherId] or {}
			table.insert(lamp_map[otherId], lampId)
		end
	end

	local count = 0
	local edges = {}
	local corners = {}
	for id, _ in pairs(lamp_map) do
		count = count + 1

		if is_corner(id) then
			table.insert(corners, id)
		elseif is_edge(id) then
			edges[id] = true
		end
	end

	lamp_map.edges = edges
	lamp_map.corners = corners
	lamp_map.count = count

	-- print(inspect(map))
	return lamp_map
end

---talking topleft to bottom right diagonals
---works only until half (the largest diagonal)
---
---
---new idea is just a visited lookup instead of all the left right stuff
---and assign x and y offsets from the middle
local function traverse_lampgrid_diagonally_and_assign_midoffsets()
	--- case when we have only the corner

	local visited_lamps = {}
	local grid_side_len = math.sqrt(lamp_map.count)
	local n_diags = 1 + 2 * (grid_side_len - 1)
	local max_diag_len = grid_side_len
	local max_mid_offset = math.floor(grid_side_len / 2)
	local half_reached = false

	local function get_top_right(tl, br)
		for _, nbr_tl in ipairs(lamp_map[tl]) do
			for _, nbr_br in ipairs(lamp_map[br]) do
				--- the two lamps of a diagonal work together to find common neighbours
				--- one is bottomleft and the other is top right
				--- the bottomleft was already visited in a previous diagonal
				if nbr_br == nbr_tl and not visited_lamps[nbr_br] then
					return nbr_br
				end
			end
		end
	end

	--- start at random corner
	--- x and y are the lamps coords with the middle lamp at (0,0)
	--- x is left to right
	--- y is bottom to top
	local first_corner = lamp_map.corners[1]
	lamp_map[first_corner].x = -max_mid_offset
	lamp_map[first_corner].y = -max_mid_offset
	local diag = { first_corner }
	visited_lamps[first_corner] = true

	for _ = 1, n_diags do
		local new_diag = {}

		---If half diagonal has not been reached yet,
		---then we still need to get new top lefts and
		---bottom rights. We're still growing the diagonal
		local new_tl
		local new_br
		if not half_reached then
			local old_tl = diag[1]
			for _, nbr in ipairs(lamp_map[old_tl]) do
				if not visited_lamps[nbr] and (is_edge(nbr) or is_corner(nbr)) then
					new_tl = nbr
				end
			end
			---here the new topleft is always above the old
			lamp_map[new_tl].x = lamp_map[old_tl].x
			lamp_map[new_tl].y = lamp_map[old_tl].y + 1
			visited_lamps[new_tl] = true

			local old_br = diag[#diag]
			for _, nbr in ipairs(lamp_map[old_br]) do
				if not visited_lamps[nbr] and (is_edge(nbr) or is_corner(nbr)) then
					new_br = nbr
				end
			end
			---here the new bottom right is always right of the old
			lamp_map[new_br].x = lamp_map[old_br].x + 1
			lamp_map[new_br].y = lamp_map[old_br].y
			visited_lamps[new_br] = true
		end

		---new tl is the first lamp on the diagonal
		if new_tl then
			table.insert(new_diag, new_tl)
		end

		for k = 1, #diag - 1 do
			local tl = diag[k]
			local br = diag[k + 1]
			local tr = get_top_right(tl, br)
			table.insert(new_diag, tr)

			lamp_map[tr].x = lamp_map[tl].x + 1
			lamp_map[tr].y = lamp_map[tl].y
			visited_lamps[tr] = true
			if lamp_map[tr].x == 0 and lamp_map[tr].y == 0 then
				print(tr, " is mid")
			end
		end

		---new br is the last lamp on the diagonal
		if new_br then
			table.insert(new_diag, new_br)
		end

		---switch on half reached
		if #new_diag == max_diag_len then
			half_reached = true
		end

		diag = new_diag
	end
end

local function part1()
	print(inspect(lamp_map))

	local diag = { lamp_map.corners[1] }
	local max_diag_len = math.sqrt(lamp_map.count)
	local mid = math.ceil(max_diag_len / 2)

	--- next diag from previous
	while #diag ~= max_diag_len do
		diag = new_diag_from_old(diag)
	end

	print(inspect(diag))

	print(diag[mid])
end

local function part2()
	-- MAGIC NUMBERS:
	-- for example
	local id = 9
	local origin1_x = 11
	local origin1_y = 20
	local origin2_x = 10
	local origin2_y = 22
	local origin3_x = 12
	local origin3_y = 20

	-- for input
	-- local id = 2026
	-- local origin1_x = 47
	-- local origin1_y = 30
	-- local origin2_x = 29
	-- local origin2_y = 59
	-- local origin3_x = 56
	-- local origin3_y = 35
	--
	--
	traverse_lampgrid_diagonally_and_assign_midoffsets()

	--     print()
	--     print()
	--   for i,l in ipairs(lamp_map) do
	--     print(i)
	-- print(inspect(l))
	--     print()
	--   end
end

local function main()
	local start_time = os.clock()

	-- local lines = utils.read_input_lines("day6_lamps/example.txt")
	local lines = utils.read_input_lines("day6_lamps/input.txt")
	build_lamp_map_from_lines(lines)

	print(lamp_map.count)
	print(inspect(lamp_map.corners))

	-- part1()
	part2()

	-- local lol =gen_possible_coords(0, 0, 20)
	-- print(#lol)
	-- print(inspect(lol))

	local end_time = os.clock()
	print("Execution time:", end_time - start_time, "seconds")
	print("Execution time:", (end_time - start_time) * 1000, "milli seconds")
	print("Execution time:", (end_time - start_time) * 1000000, "micro seconds")
end

main()
