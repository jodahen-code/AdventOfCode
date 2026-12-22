local inspect = require("inspect")


local name ={}
local lol = {x="lol"}


name.lol = lol



lol.x = "not lol"



print(inspect(name))
