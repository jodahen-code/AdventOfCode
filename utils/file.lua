local M = {}

--- Read file at path to string
---@param path string
---@return string
function M.read_input(path)
	local file = assert(io.open(path, "r"), "could not open " .. path)

	--- @type string
	local content = file:read("*a")
	file:close()
	return content
end

return M
