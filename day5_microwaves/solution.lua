-- [A]: When pressed, appends A to the displayed value. (If the displayed value was 0, it is replaced with A instead.) So, if the screen currently shows 0, pushing [3] once would change the value to 3, and pushing it a second time would change the value to 33.
-- [*A]: When pressed, multiplies the displayed value by A. If the screen currently shows 0, pushing [*11] once would leave the value as 0; if the screen currently shows 123, pushing [*11] would change the value to 1353.
-- [/A]: When pressed, divides the displayed value by A, rounded down. If the screen currently shows 118, pushing [/7] would change the value to 16; pushing [/7] again would change the value to 2.
-- [A->B]: When pressed, replaces all instances of A in the displayed value with B. If the screen currently shows 101, pushing [1->8] would change the value to 808. If the screen currently shows 0, pushing [0->8] would change the value to 8.
-- [oct]: When pressed, replaces the displayed value with the digits of its octal representation. If the screen currently shows 123, pushing [oct] would change the value to 173; pushing [oct] a second time would change the value to 255.
-- [bksp]: When pressed, removes the rightmost digit of the displayed value. (If the displayed value only had one digit, the value becomes 0 instead.) If the screen currently shows 26, pushing [bksp] would change the value to 2; pushing [bksp] a second time would change the value to 0, and pushing [bksp] again would leave the value as 0.
--
--
-- every number that they can reach with at most three button presses (starting from the screen displaying 0).
--
-- Naive solution for part1:
-- for n buttons, build all possible combinations of 3 buttons. That is n^3 and check what number results.
-- If that number wasnt found yet, then add it to reachable numbers. O(n^3)
--
--
-- Solution for part2:
-- General dfs with smart stop conditions
-- 1. Don't search from an operation-number pair when it was previously visited
-- 2. Don't search from an operation, that produces a value greater than 9999
local utils = require("utils.file")
local get_func_from_sig = require("day5_microwaves.button_types")
local inspect = require("inspect")

---Builds the map of button signature to function to execute
---@param buttons string
---@return table<string, fun(number: integer): integer>
local function build_available_buttons(buttons)
	local btn_func = {}

	--regex means: anything in square brackets
	--except squarebrackets
	for button_sig in buttons:gmatch("%[[^%[%]]*%]") do
		btn_func[button_sig] = get_func_from_sig(button_sig)
	end

	return btn_func
end

local function part1(btn_func)
	local start = 0
	local num_from_buttons = {}

	---ugly but works lol
	for sig1, func1 in pairs(btn_func) do
		for sig2, func2 in pairs(btn_func) do
			for sig3, func3 in pairs(btn_func) do
				local number = func3(func2(func1(start)))
				num_from_buttons[number] = sig1 .. sig2 .. sig3
			end
		end
	end

	local sum = 0
	for num, buttons in pairs(num_from_buttons) do
		print("Get ", num, " from ", buttons)
		sum = sum + num
	end

	print("sum: ", sum)
end

local function part2(btn_func)
	local start = 0
	local visited = {}
	local number_set = {
		[0] = true,
	}

	local function dfs(number)
		for sig, func in pairs(btn_func) do
			local new_num = func(number)
			visited[sig] = visited[sig] or {}

			if new_num <= 9999 and not visited[sig][new_num] then
				visited[sig][new_num] = true
				number_set[new_num] = true
				dfs(new_num)
			end
		end
	end

	dfs(start)

	local sum = 0
	for num, _ in pairs(number_set) do
		sum = sum + num
	end
	inspect(visited)
	print("sum: ", sum)
end

local function main()
	local start_time = os.clock()
	-- local available_buttons = utils.read_input("day5_microwaves/example.txt")
	local available_buttons = utils.read_input("day5_microwaves/input.txt")

	local btn_func = build_available_buttons(available_buttons)
	part2(btn_func)
	local end_time = os.clock()
	print("Execution time:", end_time - start_time, "seconds")
	print("Execution time:", (end_time - start_time) * 1000, "milli seconds")
	print("Execution time:", (end_time - start_time) * 1000000, "micro seconds")
end

main()
