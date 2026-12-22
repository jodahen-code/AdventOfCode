---new idea, build a sort of tree where each node is a name which can either
---be resolved or unresolved. It is resolved, when it has coordinates assigned
---
---To resolve a name, information from the data is stored at the node. There are many ways to resolve
---a node. So a search will resolve each node.

---Possible resolves
---1. simple point
---2. offset where one of both is known (resolves for two)
---3. between and with 2 resolved (resolves for the one unresolved), but there are two different calculations. One for missing middle, and one for missing edge
---4. between and, where right side is equal  but different left side. So the left sides are equal. then see if the other is resolved
---5. between and, A is between C and B ,   A is between C and H, means H == B. So if B couldn't be resolved with other ways, it
---   could resolve, if H resolves and vice verca
---6. The 0 offset, A is 0,0 from H then if A was not resolved yet, try to resolve H
---7. The most terrifying: THe combination of A is between B and C, and A is between H and G, and
---   G is <some_offset> from B (or from C) then H is -<some_offset> from C (or from B). This is due to both pairs
---   centering A and lying around the same circle arount A
---   !!We skip this case for now since it probably is overengineering

local file = require("utils.file")
local inspect = require("inspect")

local RESOLVED = 0
local UNRESOLVED = 1
local TRYING_RESOLVE = 2

local NEXT_IN_LINE_OF_TWO = 0
local BETWEEN_TWO = 1
local OFFSET = 2

---@alias SetOfNames table<string, boolean>
---@alias TableQueue table[]

---The names table holds the info of each name via lookup
---@alias NameInfo {}
---@type table<string, function|{state: 0|1|2, equivalents: SetOfNames ,  possible_resolves: TableQueue, x:integer?, y:integer? }>>
local names = {}

---This will be a lookup for cases like
--- A in between B and C
--- H in between B and C
---B and C are inserted by lexicographical order as in
---[B][C] and there sits the set of names who are in between B and c
--- A = true
--- H = true
---@type table<string, table<string, SetOfNames>>
local triplets = {}

---This will be a lookup for cases like
--- A in between B and C
--- A in between F and C
--- It will store every right side like so:
---   [A][B][C] = true
---   [A][C][B] = true
---   [A][C][F] = true
---   [A][F][C] = true
---@type table<string, table<string, SetOfNames>>
local equal_outer = {}

---When processing an in "is between" line we update the necessary
---lookups
---@param middle string
---@param outer1 string
---@param outer2 string
local function register_triplet(middle, outer1, outer2)
	local first = outer1 < outer2 and outer1 or outer2
	local sec = outer1 < outer2 and outer2 or outer1

	triplets[first] = triplets[first] or {}
	triplets[first][sec] = triplets[first][sec] or {}
	triplets[first][sec][middle] = true

	equal_outer[middle] = equal_outer[middle] or {}
	equal_outer[middle][outer1] = equal_outer[middle][outer1] or {}
	equal_outer[middle][outer2] = equal_outer[middle][outer2] or {}
	equal_outer[middle][outer1][outer2] = true
	equal_outer[middle][outer2][outer1] = true
end

function names:init_name_if_not_already(name)
	local default_info = {
		x = nil,
		y = nil,
		equivalents = {},
		possible_resolves = {},
		state = UNRESOLVED,
	}

	self[name] = self[name] or default_info
end

local indent = 0
function names:resolve(name)
	local name_info = self[name]

	---We only try to resolve UNRESOLVED names
	if name_info.state == RESOLVED then
		return name_info.x, name_info.y
	elseif name_info.state == TRYING_RESOLVE then
		return nil
	end

	name_info.state = TRYING_RESOLVE

	---Debug
	for i = 0, indent do
		io.write("  ")
	end
	print("Trying to resolve for ", name)
	indent = indent + 1
	if name == "MWCDJ" then
		print("look at MWCDJ")
	end

	local equivalents = self[name].equivalents
	local possible_resolves = self[name].possible_resolves

	for equal, _ in pairs(equivalents) do
		local x, y = self:resolve(equal)
		if x and y then
			name_info.x = x
			name_info.y = y
			name_info.state = RESOLVED

			---Debug
			indent = indent - 1
			for i = 0, indent do
				io.write("  ")
			end
			print("RESOLVED", name)

			return x, y
		end
	end

	for _, next in ipairs(possible_resolves) do
		local x, y = self:handle_possible_resolve(name, next)
		if x and y then
			---Debug
			indent = indent - 1
			for i = 0, indent do
				io.write("  ")
			end
			print("RESOLVED", name)

			return x, y
		end
	end

	name_info.state = UNRESOLVED

	indent = indent - 1
	for i = 0, indent do
		io.write("  ")
	end
	print("UNRESOLVABLE ", name, "depth", indent)

	return nil
end

function names:handle_possible_resolve(name, possible_resolve)
	local resolve_type = possible_resolve.resolve_type
	if not resolve_type then
		return nil
	end

	local resolve_handlers = {
		[OFFSET] = function()
			local from = possible_resolve.from
			local to = name
			local dx = possible_resolve.dx
			local dy = possible_resolve.dy

			local x, y = self:resolve(from)

			if not x or not y then
				return nil
			end

			---from resolved, that means with the offset
			---relationship in mind we can resolve for name
			names[to].x = x + dx
			names[to].y = y + dy
			names[to].state = RESOLVED
			return names[to].x, names[to].y
		end,
		[BETWEEN_TWO] = function()
			local outer1 = possible_resolve.outer1
			local outer2 = possible_resolve.outer2
			local mid = name

			local x1, y1 = self:resolve(outer1)

			if not x1 or not y1 then
				return nil
			end

			local x2, y2 = self:resolve(outer2)
			if not x2 or not y2 then
				return nil
			end

			names[mid].x = (x2 - x1) / 2 + x1
			names[mid].y = (y2 - y1) / 2 + y1

			local l = names[mid].x
			local lol = names[mid].y
			local ldowned = (x2 - x1) // 2 + x1

			if l - ldowned > 0 then
				print("GOTCHA")
			end

			names[mid].state = RESOLVED
			return names[mid].x, names[mid].y
		end,
		[NEXT_IN_LINE_OF_TWO] = function()
			local outer = possible_resolve.outer
			local mid = possible_resolve.mid

			local x1, y1 = self:resolve(outer)

			if not x1 or not y1 then
				return nil
			end

			local x_mid, y_mid = self:resolve(mid)
			if not x_mid or not y_mid then
				return nil
			end

			names[name].x = (x_mid - x1) + x_mid
			names[name].y = (y_mid - y1) + y_mid
			names[name].state = RESOLVED
			return names[name].x, names[name].y
		end,
	}

	if not resolve_handlers[possible_resolve.resolve_type] then
		print("Resolve type ", possible_resolve.resolve_type, " is not supported")
		return nil
	end

	return resolve_handlers[possible_resolve.resolve_type]()
end

local names_builder = {}
names_builder.pattern_handlers = {
	{
		pattern = "(%u+) is at (%d+),(%d+)",
		handler = function(name, x, y)
			names:init_name_if_not_already(name)
			names[name].state = RESOLVED
			names[name].x = math.tointeger(x)
			names[name].y = math.tointeger(y)
		end,
	},
	{
		pattern = "^(%u+) is ([%+%-]%d+),([%+%-]%d+) from (%u+)$",
		handler = function(to, x_offset, y_offset, from)
			names:init_name_if_not_already(to)
			names:init_name_if_not_already(from)
			local dx = math.tointeger(x_offset)
			local dy = math.tointeger(y_offset)

			---If offsets are 0 its basically an aliasing
			if dy == 0 and dx == 0 then
				table.insert(names[to].equivalents, from)
				table.insert(names[from].equivalents, to)
				return
			end

			local offset_resolve = {
				resolve_type = OFFSET,
				dx = dx,
				dy = dy,
				from = from,
			}
			table.insert(names[to].possible_resolves, offset_resolve)

			offset_resolve = {
				resolve_type = OFFSET,
				dx = -dx,
				dy = -dy,
				from = to,
			}
			table.insert(names[from].possible_resolves, offset_resolve)
		end,
	},
	{
		pattern = "^(%u+) is between (%u+) and (%u+)$",
		handler = function(mid, outer1, outer2)
			names:init_name_if_not_already(mid)
			names:init_name_if_not_already(outer1)
			names:init_name_if_not_already(outer2)

			local resolve = {
				resolve_type = BETWEEN_TWO,
				outer1 = outer1,
				outer2 = outer2,
			}
			table.insert(names[mid].possible_resolves, resolve)

			resolve = {
				resolve_type = NEXT_IN_LINE_OF_TWO,
				mid = mid,
				outer = outer1,
			}
			table.insert(names[outer2].possible_resolves, resolve)

			resolve = {
				resolve_type = NEXT_IN_LINE_OF_TWO,
				mid = mid,
				outer = outer2,
			}
			table.insert(names[outer1].possible_resolves, resolve)

			register_triplet(mid, outer1, outer2)
		end,
	},
}

---AAND another case missing
--- B -- A -- C
--- ^         ^
--- H -- G -- J
---
--- Given a structure like the one above. Where A in between B and C. And B offset to H and C offset to J
--- And G in between H and J. Then there is indirect offset relationship between A and G calculated by the
--- sum of the others halved:   pos G = pos A + (dBH + dCJ)/2
--- or dAG = (dBH + dCJ)/2
---
--- Similarly if
--- B -- A -- C     B -- A -- C
---      ^    ^ or  ^    ^
--- H -- G -- J     H -- G -- J
---
--- Then the calculation is
--- dBH = 2*dAG - dCJ
--- dCJ = 2*dAG - dBH
--- pos H = pos B + 2*dAG - dCJ
--- pos J = pos C + 2*dAG - dBH
---
--- In short, we get new possible offset resolves
local function find_indirect_triplet_offsets()
	for outer1, paired_outers in pairs(triplets) do
		for outer2, mids in pairs(paired_outers) do
			--- for all offsets of outer2
			for _, resolve1 in ipairs(names[outer2].possible_resolves) do
				if resolve1.resolve_type ~= OFFSET then
					goto continue
				end

				local offset_info_from_outer_offset = resolve1
				local outer2_offset_name = offset_info_from_outer_offset.from

				---find if outer2_offset_name is an outer in a triplet
				for first_outer, others in pairs(triplets) do
					for sec_outer, offset_mids in pairs(others) do
						local paired_other
						if outer2_offset_name == first_outer then
							paired_other = sec_outer
						elseif outer2_offset_name == sec_outer then
							paired_other = first_outer
						else
							goto continue
						end

						---if the other outer in that triplet is an offset to outer 1
						for _, resolve2 in ipairs(names[paired_other].possible_resolves) do
							if resolve2.resolve_type ~= OFFSET then
								goto continue
							end

							local offset_info_from_outer1 = resolve2
							local paired_other_offset_name = offset_info_from_outer1.from

							if outer1 == paired_other_offset_name then
								---add the calculated mid offset (from any mid in mids to the mid in between  offset-outer1  and offset-outer2) to any mid in mids
								local dx1 = offset_info_from_outer_offset.dx
								local dy1 = offset_info_from_outer_offset.dy
								local dx2 = -offset_info_from_outer1.dx
								local dy2 = -offset_info_from_outer1.dy

								-- any mid since they're all equal
								local mid
								local offset_mid
								for name, _ in pairs(offset_mids) do
									mid = name
									break
								end
								for name, _ in pairs(mids) do
									offset_mid = name
									break
								end

								local d_mid_x = ((dx2 + dx1) / 2)
								local d_mid_y = ((dy2 + dy1) / 2)

								local l = ((dy2 + dy1) // 2)

								if d_mid_y - l > 0 then
									print("GOTCHA")
								end

								if outer1 == "NM" or outer2 == "NM" then
									print("wiar")
								end

								---for offset_mid
								local offset_resolve = {
									resolve_type = OFFSET,
									dx = d_mid_x,
									dy = d_mid_y,
									from = mid,
								}
								table.insert(names[offset_mid].possible_resolves, offset_resolve)

								if offset_mid == "HW" or offset_mid == "MKFDG" then
									print()
								end
								offset_resolve = {
									resolve_type = OFFSET,
									dx = -d_mid_x,
									dy = -d_mid_y,
									from = offset_mid,
								}
								table.insert(names[mid].possible_resolves, offset_resolve)
							end

							::continue::
						end
						::continue::
					end
				end
				::continue::
			end

			--- for all mids
			---   for all offsets of this mid
			---      for all offsets of outer1
			---          if outer1-offset is an outer to offset-mid, then
			---
			---           set new offset for outer2 to the other outer to offset-mid ONLY IF there isn't one already
			---
			---
			---      for all offsets of outer2
			---          if outer2-offset is an outer to offset-mid, then
			---           set new offset for outer1 to the other outer to offset-mid ONLY IF there isn't one already
			---
		end
	end
end

function names_builder:build_from_lines(lines)
	for _, line in ipairs(lines) do
		for _, entry in ipairs(self.pattern_handlers) do
			local captures = { line:match(entry.pattern) }

			if #captures > 0 then
				entry.handler(table.unpack(captures))
			end
		end
	end

	---TODO: evaluate the equal_outer and same_name_in_between_names
	---also reflect whether to use sets or lists in the lookups

	---NOTE: ugly but works
	---NCNSV
	for _, other_outers in pairs(triplets) do
		for _, set_of_mids in pairs(other_outers) do
			for mid, _ in pairs(set_of_mids) do
				for other_mid, _ in pairs(set_of_mids) do
					if mid ~= other_mid then
						names[mid].equivalents[other_mid] = true
					end
				end
			end
		end
	end

	for _, outers in pairs(equal_outer) do
		for _, set_of_equal_outers in pairs(outers) do
			for name, _ in pairs(set_of_equal_outers) do
				for other_name, _ in pairs(set_of_equal_outers) do
					if name ~= other_name then
						names[name].equivalents[other_name] = true
					end
				end
			end
		end
	end

	---NOTE: Missing case:
	--- A is between B and C
	--- H is between B and C
	--- H is between X and Y
	--- F is between X and Y
	---
	--- This will be stored as
	--- A equal to H
	--- F equal to H
	--- H equal to A,F
	---
	--- But A and F should be equal too.
	--- So we have to synchronize all equivalents
	for _, name_info in pairs(names) do
		if type(name_info) == "function" then
			goto continue
		end

		if _ == "DPQGF" then
			print("HERE")
		end

		for equal, _ in pairs(name_info.equivalents) do
			for other_equal, _ in pairs(name_info.equivalents) do
				if equal ~= other_equal then
					names[equal].equivalents[other_equal] = true
				end
			end
		end
		::continue::
	end

	find_indirect_triplet_offsets()

	print(inspect(names))
end

local function part1(lines)
	names_builder:build_from_lines(lines)

	-- print(inspect(names))
	print("SHOVEL", inspect(names["SHOVEL"])) --
	print("SHOVEL", names:resolve("SHOVEL"))

	print("X", inspect(names["X"]))
	local x, y = names:resolve("X")
	print("X", x, y)
	-- print("G", inspect(names["G"]))
	-- print("G resolve:", names:resolve("G") or "can't be resolved")
	-- print(inspect(equal_outer))
	-- print(inspect(same_name_in_between_names))
end

local function main()
	local start_time = os.clock()

	-- local lines = file.read_input_lines("day7_shovel/example.txt")
	local lines = file.read_input_lines("day7_shovel/input.txt")

	part1(lines)

	local end_time = os.clock()

	print()
	print()
	print()
	print("Execution time:", end_time - start_time, "seconds")
	print("Execution time:", (end_time - start_time) * 1000, "milli seconds")
	print("Execution time:", (end_time - start_time) * 1000000, "micro seconds")
end

main()
