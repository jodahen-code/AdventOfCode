local utils = require("utils.file")

local instruction_set = "roygbv"

---checks if pattern can be repeated to fit the length of
---instruction_set and match it
---@param pattern string
---@param to_match string
---@return boolean
local function is_repeat_match(pattern, to_match)
	pattern = pattern:rep(math.ceil(#to_match / #pattern)):sub(1, #to_match)

	for i = 1, #to_match do
		local c = to_match:sub(i, i)
		if c ~= "?" and c ~= pattern:sub(i, i) then
			return false
		end
	end

	return true
end

---recusively append characters until the pattern has reached a certain length
---then check repeat match
---@param curr_pattern string
---@param n_to_add integer
---@param to_match string
---@return string|nil
local function find_repeat_match(curr_pattern, n_to_add, to_match)
	if n_to_add == 0 then
		--- all chars added. time to check for repeat match
		if #curr_pattern == 0 then
			return nil
		elseif is_repeat_match(curr_pattern, to_match) then
			return curr_pattern
		else
			return nil
		end
	else
		for i = 1, #instruction_set do
			local c = instruction_set:sub(i, i)
			local match = find_repeat_match(curr_pattern .. c, n_to_add - 1, to_match)
			if match then
				return match
			end
		end
	end
end

local function find_period_failure(period, barcode)
	local positions = {}
	for i = 1, #barcode do
		local c = barcode:sub(i, i)
		local pos = i % period
		if c == "?" then
			goto continue
		end

		if positions[pos] == nil then
			positions[pos] = c
		elseif positions[pos] ~= c then
			return true
		end

		::continue::
	end
  return false
end

---solve the puzzle
---@param barcodes string[]
local function part1(barcodes)
	local sum = 0
	for _, line in ipairs(barcodes) do
		print(_, line)

		---set the first characters if possible
		---its the first non '?' and different characters
		local start = ""
		for i = 1, #line do
			if line:sub(i, i) == "?" then
				break
			elseif start:find(line:sub(i, i)) then
				break
			end
			start = start .. line:sub(i, i)
		end

		for max_to_add = 0, #line - #start do
			local match = find_repeat_match(start, max_to_add, line)

			if match then
				print("Shortest instruction: ", match, "length: ", #match)
				sum = sum + #match
				break
			end
		end
	end

	print("Total number of instructions required: ", sum)
end

---solve the puzzle
---@param barcode string
local function part2(barcode)
	for period = 1, #barcode do
		if not find_period_failure(period, barcode) then
			print("Maximum period: ", period)
			return
		end
	end
end

local function main()
	local barcodes = utils.read_input_lines("day4_barcodes/input.txt")

	-- part1(barcodes)
	part2(table.concat(barcodes))
end

main()
