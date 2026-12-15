---day5 button helpers
-- [A]: When pressed, appends A to the displayed value. (If the displayed value was 0, it is replaced with A instead.) So, if the screen currently shows 0, pushing [3] once would change the value to 3, and pushing it a second time would change the value to 33.
-- [*A]: When pressed, multiplies the displayed value by A. If the screen currently shows 0, pushing [*11] once would leave the value as 0; if the screen currently shows 123, pushing [*11] would change the value to 1353.
-- [/A]: When pressed, divides the displayed value by A, rounded down. If the screen currently shows 118, pushing [/7] would change the value to 16; pushing [/7] again would change the value to 2.
-- [A->B]: When pressed, replaces all instances of A in the displayed value with B. If the screen currently shows 101, pushing [1->8] would change the value to 808. If the screen currently shows 0, pushing [0->8] would change the value to 8.
-- [oct]: When pressed, replaces the displayed value with the digits of its octal representation. If the screen currently shows 123, pushing [oct] would change the value to 173; pushing [oct] a second time would change the value to 255.
-- [bksp]: When pressed, removes the rightmost digit of the displayed value. (If the displayed value only had one digit, the value becomes 0 instead.) If the screen currently shows 26, pushing [bksp] would change the value to 2; pushing [bksp] a second time would change the value to 0, and pushing [bksp] again would leave the value as 0.

local DIGIT_APPEND = "%[(%d)%]"
local MULT = "%[%*(%d)%]"
local DIV = "%[/(%d)%]"
local REPLACE = "%[(%d)->(%d)%]"
local REPLACE = "%[(%d)->(%d)%]"
---get function for button signature
---@param sig string
---@return fun(number: integer): integer
local function get_btn_func_from_sig(sig)
	print(sig)
	local digit_to_append = tonumber(sig:match(DIGIT_APPEND))
	local number_to_multiply_with = tonumber(sig:match(MULT))
	local number_to_divide_by = tonumber(sig:match(DIV))
	local replacee, replacer = sig:match(REPLACE)

	if digit_to_append then
		return function(number)
			if number == 0 then
				return digit_to_append
			end
			return number * 10 + digit_to_append
		end
	elseif number_to_multiply_with then
		return function(number)
			return number * number_to_multiply_with
		end
	elseif number_to_divide_by then
		return function(number)
			return math.floor((number / number_to_divide_by))
		end
	elseif replacee and replacer then
		return function(number)
			local s = tostring(number)
			local repl = s:gsub(replacee, replacer)
			return tonumber(repl)
		end
	elseif sig == "[oct]" then
		return function(number)
			local digit
			local shift = 1
			local out = 0
			while number ~= 0 do
				digit = number % 8
				out = out + digit * shift
				shift = shift * 10
				number = math.floor(number / 8)
			end
			return out
		end
	elseif sig == "[bksp]" then
		return function(number)
			return math.floor(number / 10)
		end
	else
		error("The button signature " .. sig .. " is not supported.")
	end
end

return get_btn_func_from_sig
