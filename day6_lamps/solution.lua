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
local function new_diag_from_old(old_diag)
	--- case when we have only the corner
	if #old_diag == 1 then
		local old = old_diag[1]
		local tl = lamp_map[old][1]
		local br = lamp_map[old][2]
		lamp_map[tl].down = old
		lamp_map[br].left = old

		lamp_map[old].up = tl
		lamp_map[old].right = br

		return { lamp_map[old][1], lamp_map[old][2] }
	end

	local old_tl = old_diag[1]
	local old_br = old_diag[#old_diag]

	local function is_other_above(lamp_id, other)
		return (is_edge(other) or is_corner(other)) and other ~= lamp_map[lamp_id].down
	end

	local function is_other_to_the_right(lamp_id, other)
		return (is_edge(other) or is_corner(other)) and other ~= lamp_map[lamp_id].left
	end

	local function get_top_right(tl, br)
		for _, nbr_tl in ipairs(lamp_map[tl]) do
			for _, nbr_br in ipairs(lamp_map[br]) do
				if nbr_br == nbr_tl and lamp_map[br].left ~= nbr_br and not lamp_map[tl].down ~= nbr_tl then
					return nbr_br
				end
			end
		end
	end

	local new_tl
	for _, neighbour in ipairs(lamp_map[old_tl]) do
		if is_other_above(old_tl, neighbour) then
			new_tl = neighbour
		end
	end
	lamp_map[old_tl].up = new_tl
	lamp_map[new_tl].down = old_tl

	local new_br
	for _, neighbour in ipairs(lamp_map[old_br]) do
		if is_other_to_the_right(old_br, neighbour) then
			new_br = neighbour
		end
	end
	lamp_map[old_br].right = new_br
	lamp_map[new_br].left = old_br

	local new_diag = { new_tl }

	for i = 1, #old_diag - 1 do
		local tl = old_diag[i]
		local br = old_diag[i + 1]
		local next = get_top_right(tl, br)
		table.insert(new_diag, next)

		lamp_map[br].top = next
		lamp_map[tl].right = next

		lamp_map[next].down = br
		lamp_map[next].left = tl
	end

	table.insert(new_diag, new_br)

	return new_diag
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



local function gen_possible_coords(origin_x, origin_y, distance)
	local offsets = {}

	for i = 0, distance do
		local x = i
		local y = distance - i
		table.insert(offsets, { x = origin_x + x, y = origin_y + y, offsetx = x, offsety = y })
		table.insert(offsets, { x = origin_x - x, y = origin_y - y, offsetx = -x, offsety = -y })
		if x ~= 0 and y ~= 0 then
			table.insert(offsets, { x = origin_x - x, y = origin_y + y, offsetx = - x, offsety = y  })
			table.insert(offsets, { x = origin_x + x, y = origin_y - y, offsetx = x, offsety = -y })
		end
	end
	return offsets
end

local function points_are_equal(...)
	if select("#", ...) == 0 then
		return nil
	end

	local points = { ... }

	local x = points[1].x
	local y = points[1].y

	for _, p in ipairs(points) do
		if p.x ~= x or p.y ~= y then
			return false
		end
	end

	return true
end

local function part2()
	--- use bfs for shortest paths
	local function bfs_assign_dist_from_start(start)
		local queue = { start }
		local visited = {}

		lamp_map[start]["dist_from_" .. start] = 0
		visited[start] = true
		while #queue ~= 0 do
			local curr = table.remove(queue, 1)

			for _, nbr in ipairs(lamp_map[curr]) do
				if not visited[nbr] then
					local label = "dist_from_" .. start
					table.insert(queue, nbr)
					visited[nbr] = true
					--- only set if not previously set.
					lamp_map[nbr][label] = lamp_map[curr][label] + 1
				end
			end
		end
	end

	print("first bfs")
	bfs_assign_dist_from_start(1)
	print("second bfs")
	bfs_assign_dist_from_start(2)
	print("third bfs")
	bfs_assign_dist_from_start(3)

	-- MAGIC NUMBERS:
	-- for example
	-- local id = 9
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

	print(inspect(lamp_map[id]))
	local dist1 = lamp_map[id]["dist_from_1"]
	local dist2 = lamp_map[id]["dist_from_2"]
	local dist3 = lamp_map[id]["dist_from_3"]

	print("going into hte loops")
	local coords1 = gen_possible_coords(origin1_x, origin1_y, dist1)
	local coords2 = gen_possible_coords(origin2_x, origin2_y, dist2)
	local coords3 = gen_possible_coords(origin3_x, origin3_y, dist3)

	for _, p1 in ipairs(coords1) do
		for _, p2 in ipairs(coords2) do
			for _, p3 in ipairs(coords3) do
				if points_are_equal(p1, p2, p3) then
          print()
					print("Together at: ", inspect(p1), inspect(p2) ,inspect(p3))
          print()
				end
			end
		end
	end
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
