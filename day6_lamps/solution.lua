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

local lamps = {}

lamps.map = {}

local function merge(a, b)
	for k, v in pairs(b) do
		a[k] = v
	end
	return a
end

local function is_edge(lampId)
	return #lamps.map[lampId] == 3
end

local function is_corner(lampId)
	return #lamps.map[lampId] == 2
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

		lamps.map[lampId] = lamps.map[lampId] or {}

		for other in tail:gmatch("%d+") do
			local otherId = math.tointeger(other)
			assert(otherId, "otherId couldn't be interpreted as integer otherId=", otherId)
			table.insert(lamps.map[lampId], otherId)

			lamps.map[otherId] = lamps.map[otherId] or {}
			table.insert(lamps.map[otherId], lampId)
		end
	end

	local count = 0
	local edges = {}
	local corners = {}
	for id, _ in pairs(lamps.map) do
		count = count + 1

		if is_corner(id) then
			table.insert(corners, id)
		elseif is_edge(id) then
			edges[id] = true
		end
	end

	lamps.edges = edges
	lamps.corners = corners
	lamps.count = count

	-- print(inspect(map))
	return lamps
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
	local grid_side_len = math.sqrt(lamps.count)
	local n_diags = 1 + 2 * (grid_side_len - 1)
	local max_diag_len = grid_side_len
	local max_mid_offset = math.floor(grid_side_len / 2)
	local half_reached = false

	local function get_top_right(tl, br)
		for _, nbr_tl in ipairs(lamps.map[tl]) do
			for _, nbr_br in ipairs(lamps.map[br]) do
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
	local first_corner = lamps.corners[1]
	lamps.map[first_corner].x = -max_mid_offset
	lamps.map[first_corner].y = -max_mid_offset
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
			for _, nbr in ipairs(lamps.map[old_tl]) do
				if not visited_lamps[nbr] and (is_edge(nbr) or is_corner(nbr)) then
					new_tl = nbr
				end
			end
			---here the new topleft is always above the old
			lamps.map[new_tl].x = lamps.map[old_tl].x
			lamps.map[new_tl].y = lamps.map[old_tl].y + 1
			visited_lamps[new_tl] = true

			local old_br = diag[#diag]
			for _, nbr in ipairs(lamps.map[old_br]) do
				if not visited_lamps[nbr] and (is_edge(nbr) or is_corner(nbr)) then
					new_br = nbr
				end
			end
			---here the new bottom right is always right of the old
			lamps.map[new_br].x = lamps.map[old_br].x + 1
			lamps.map[new_br].y = lamps.map[old_br].y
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

			lamps.map[tr].x = lamps.map[tl].x + 1
			lamps.map[tr].y = lamps.map[tl].y
			visited_lamps[tr] = true
			if lamps.map[tr].x == 0 and lamps.map[tr].y == 0 then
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
	print(inspect(lamps.map))

	local diag = { lamps.corners[1] }
	local max_diag_len = math.sqrt(lamps.count)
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
	-- local id = 7
	-- local origin1_x = 11
	-- local origin1_y = 20
	-- local origin2_x = 10
	-- local origin2_y = 22
	-- local origin3_x = 12
	-- local origin3_y = 20

	-- for input
	local id = 2026
	local origin1_x = 47
	local origin1_y = 30
	local origin2_x = 29
	local origin2_y = 59
	local origin3_x = 56
	local origin3_y = 35

	traverse_lampgrid_diagonally_and_assign_midoffsets()

	---check all 4 rotations of the midoffset coord system
	---then transpose and check all the transposed 4 rotations
	---Each check calculates the offset of its coord to the given coord for 1.
	---Then it applies the same offset to the coords of 2 and 3, which then must each match
	---their respective given coords. Then we know the coord system is valid and check
	---the coords of the lamp with id

	local function rotate_coords_90_math_neg()
		for _, lamp_info in pairs(lamps.map) do
			local tmp_x = lamp_info.x
			lamp_info.x = -lamp_info.y
			lamp_info.y = tmp_x
		end
	end

	local function transpose_coords()
		for _, lamp_info in pairs(lamps.map) do
			local tmp_x = lamp_info.x
			lamp_info.x = lamp_info.y
			lamp_info.y = tmp_x
		end
	end

	local function do_coords_pass()
		local x1 = lamps.map[1].x
		local y1 = lamps.map[1].y

		local offsetx = origin1_x - x1
		local offsety = origin1_y - y1

		print("Working with offset: ", offsetx, offsety)

		local x3 = lamps.map[3].x
		local y3 = lamps.map[3].y
		if x3 + offsetx ~= origin3_x or y3 + offsety ~= origin3_y then
			print("Coords failed for 3 which wants", origin3_x, origin3_y, "but got", x3 + offsetx, y3 + offsety)
			return false
		end

		local x2 = lamps.map[2].x
		local y2 = lamps.map[2].y
		if x2 + offsetx ~= origin2_x or y2 + offsety ~= origin2_y then
			print("Coords failed for 2 which wants", origin2_x, origin2_y, "but got", x2 + offsetx, y2 + offsety)
			return false
		end

		print("coords passed with offset", offsetx, offsety)
		return true, offsetx, offsety
	end

	for i = 1, 8 do
		if i == 5 then
			transpose_coords()
		end

		local passed, offsetx, offsety = do_coords_pass()

		if passed then
			print("lamp: ", id, " x: ", lamps.map[id].x + offsetx, "y: ", lamps.map[id].y + offsety)
			return
		end

		rotate_coords_90_math_neg()
	end
end

local function main()
	local start_time = os.clock()

	-- local lines = utils.read_input_lines("day6_lamps/example.txt")
	local lines = utils.read_input_lines("day6_lamps/input.txt")
	build_lamp_map_from_lines(lines)

	-- part1()
	part2()

	local end_time = os.clock()
	print("Execution time:", end_time - start_time, "seconds")
	print("Execution time:", (end_time - start_time) * 1000, "milli seconds")
	print("Execution time:", (end_time - start_time) * 1000000, "micro seconds")
end

main()
