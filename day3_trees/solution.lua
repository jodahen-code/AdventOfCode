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

---parse to tree lookup
---@param input string # the field to lookup
---@return boolean[][]
local function parse(input)
	---@type boolean[][] # rows and columns of a field. true for tree
	local tree_lookup = {}

	for line in input:gmatch("[^\r\n]+") do
		---@type boolean[]
		local row = {}

		for i = 1, #line do
			if line:sub(i, i) == "#" then
				table.insert(row, i, true)
			else
				table.insert(row, i, false)
			end
		end

		table.insert(tree_lookup, row)
	end

	return tree_lookup
end

---given a top left corner in the grid and a square size
---check all possible rotations for an existing tree in tree_lookup
---@param top_left { row: integer, col: integer}
---@param square_size integer
---@param tree_lookup boolean[][]
---@return integer
local function get_amount_of_trees_rotated(top_left, square_size, tree_lookup)
	local count = 0
	for rot = 0, square_size - 2 do
		-- print("Rot: ", rot)
		-- io.write("Top left:", top_left.row, " ", top_left.col + rot)
		-- print()
		-- io.write("Top right:", top_left.row + square_size - 1 + rot, " ", top_left.col)
		if
			tree_lookup[top_left.row][top_left.col + rot] -- top left corner
			and tree_lookup[top_left.row + square_size - 1 - rot][top_left.col] -- bottom left corner
			and tree_lookup[top_left.row + square_size - 1][top_left.col + square_size - 1 - rot] -- bottom right corner
			and tree_lookup[top_left.row + rot][top_left.col + square_size - 1] -- top right corner
		then
			count = count + 1
			print(top_left.row, top_left.col)
		end
	end

	return count
end

local function get_amount_of_squares_for_squaresize(square_size, tree_lookup)
	local n_rows = #tree_lookup
	local n_cols = #tree_lookup[1]
	local min = math.min(n_rows, n_cols)

	local count = 0

	print("SS: ", square_size)
	for row = 1, min - square_size + 1 + math.max(0, n_rows - n_cols) do
		for col = 1, min - square_size + 1 + math.max(0, n_cols - n_rows) do
			-- check for square of square_size
			count = count + get_amount_of_trees_rotated({ row = row, col = col }, square_size, tree_lookup)
		end
	end

	return count
end

---solve the puzzle
---@param tree_lookup boolean[][]
local function part1(tree_lookup)
	local count = 0
	local max_square_size = math.min(#tree_lookup, #tree_lookup[1])

	--check all possible squares in a field
	--min size is 2
	for size = max_square_size, 2, -1 do
		count = count + get_amount_of_squares_for_squaresize(size, tree_lookup)
	end

	print("Got ", count)
end

local function main()
	local input = read_input("input.txt")
	print(input)
	local tree_lookup = parse(input)

	part1(tree_lookup)
end

main()
