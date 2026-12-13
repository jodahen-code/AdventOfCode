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

--- Read file at path to array of lines
---@param path string
---@return string[] # array of lines
function M.read_input_lines(path)
	local lines = {}
	for line in io.lines(path) do
		table.insert(lines, line)
	end
	return lines
end

return M
