---This file is all about mapping a group of strings each called "name" to one value
---Basically a Table where the key is an unordered set of strings that map to a value
---The main overhead is memory, since there will be a lookup for each existing name to
---it's value. And a lookup for each name to a list of its other group members

local inspect = require("inspect")

local M = {}

---dict to lists of names
---but each entry only holds a reference to the list of all the
---names of a group
---@type table<string, string[]>
local groups = {}

---Quick lookup for the value the group holds
---each element of the same group maps to the same value
---this integrity is kept through the other methods
---@type table<string, any>
local group_value = {}

---Lets the user decide whether to overwrite the existing group
---this name is in or whether to edit the exiting group
---@param name string
---@return boolean
function M.is_name_already_registered(name)
	return groups[name] ~= nil
end

function M.are_in_same_group(name1, name2)
	return groups[name1] == groups[name2]
end

function M.add_name_to_group(repr, name)
	if not name then
		return
	end

	if not groups[repr] then
		error("group must exist before adding another name")
	end

	table.insert(groups[repr], name)
	groups[name] = groups[repr]

	group_value[name] = group_value[repr]
end

---With the list of other names in the group of the
---representative repr, update the value for each
---@param repr string
---@param value any
function M.update_group_value(repr, value)
	for _, other in ipairs(groups[repr]) do
		group_value[other] = value
	end
end

function M.new_group(...)
	local group = { ... }
	print("group", inspect(group))
	for _, name in ipairs(group) do
		groups[name] = group
	end
end

function M.get_group_value(repr)
	return group_value[repr]
end

---Merge the two grops represented by
---the two parameters
---@param repr_l string
---@param repr_r string
---@param merged_value any
function M.merge(repr_l, repr_r, merged_value)
	---skip if same group
	if groups[repr_l] == groups[repr_r] then
		return
	end

	local left_group = groups[repr_l]
	local right_group = groups[repr_r]

	local merged = {}
	for _, v in ipairs(left_group) do
		table.insert(merged, v)
	end

	for _, v in ipairs(right_group) do
		table.insert(merged, v)
	end

	M.new_group(table.unpack(merged))
	M.update_group_value(repr_l, merged_value)
end


--- TESTS:
-- M.new_group("L", "O", "LO")
-- M.new_group("A", "T", "TA")
--
-- M.merge("O", "A", 1234)
--
-- print(inspect(groups))
-- print(inspect(group_value))
--
-- print(inspect(M.update_group_value("L", "LOOOOOOL")))
-- print(inspect(group_value["LO"]))

return M
