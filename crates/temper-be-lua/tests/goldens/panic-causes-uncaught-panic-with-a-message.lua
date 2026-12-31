local temper = require("temper-core")

---@class panic-causes-uncaught-panic-with-a-message.Problem
---@field message string
---@field cause any

---@class panic-causes-uncaught-panic-with-a-message.Problem.type: temper.Type
local Problem = temper.error_type("panic-causes-uncaught-panic-with-a-message.Problem")

---@class panic-causes-uncaught-panic-with-a-message.NotPositive: panic-causes-uncaught-panic-with-a-message.Problem
---@field n integer
---@field message string

---@class panic-causes-uncaught-panic-with-a-message.NotPositive.type: temper.Type
---@operator call: panic-causes-uncaught-panic-with-a-message.NotPositive
local NotPositive = temper.type("panic-causes-uncaught-panic-with-a-message.NotPositive", Problem)

---@param this panic-causes-uncaught-panic-with-a-message.NotPositive
---@param n integer
function NotPositive.constructor(this, n)
  this.n = n
end

---@param this panic-causes-uncaught-panic-with-a-message.NotPositive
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

---@param why string
---@return integer
local function stop(why)
  error("stopped: " .. why)
end

temper.log("before")
---@type integer
local t
if not temper.catch(function()
  t = positive(3)
end, NotPositive) then
  t = 0
end
temper.log("after " .. stop(t .. " reasons"))

return {}
