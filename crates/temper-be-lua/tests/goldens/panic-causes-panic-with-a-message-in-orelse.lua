local temper = require("temper-core")

---@class panic-causes-panic-with-a-message-in-orelse.Problem
---@field message string
---@field cause any

---@class panic-causes-panic-with-a-message-in-orelse.Problem.type: temper.Type
local Problem = temper.error_type("panic-causes-panic-with-a-message-in-orelse.Problem")

---@class panic-causes-panic-with-a-message-in-orelse.NotPositive: panic-causes-panic-with-a-message-in-orelse.Problem
---@field n integer
---@field message string

---@class panic-causes-panic-with-a-message-in-orelse.NotPositive.type: temper.Type
---@operator call: panic-causes-panic-with-a-message-in-orelse.NotPositive
local NotPositive = temper.type("panic-causes-panic-with-a-message-in-orelse.NotPositive", Problem)

---@param this panic-causes-panic-with-a-message-in-orelse.NotPositive
---@param n integer
function NotPositive.constructor(this, n)
  this.n = n
end

---@param this panic-causes-panic-with-a-message-in-orelse.NotPositive
---@return string
function NotPositive.get.message(this)
  return "not positive (n: " .. this.n .. ")"
end

---@param n integer
---@return integer
local function positive(n)
  if n <= 0 then
    error(NotPositive(n))
  end
  return n
end

---@param n integer
---@return integer
local function checked(n)
  ---@type integer
  local t
  local t_1, failure = temper.catch(function()
    t = positive(n)
  end, NotPositive)
  if not t_1 then
    error(("bad count " .. n) .. "\ncaused by: " .. tostring(failure))
  end
  return t
end

temper.log("before")
temper.log("after " .. checked(-4))

return {}
