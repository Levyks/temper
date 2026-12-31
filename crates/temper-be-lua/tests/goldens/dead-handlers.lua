local temper = require("temper-core")

---@param n integer
---@return integer
local function caught(n)
  return n + 1 > 2147483647 and n + 1 - 4294967296 or n + 1
end

---@param n integer
---@return integer
local function orElse(n)
  return n + 2 > 2147483647 and n + 2 - 4294967296 or n + 2
end

temper.log(tostring(caught(1)))
temper.log(tostring(orElse(1)))
temper.log("caught")
temper.log("or else")

return {}
