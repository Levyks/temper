local temper = require("temper-core")
local greet = require("modules/helpers/deep").greet
local twice = require("modules/helpers").twice
local intDoubled = require("modules/helpers").intDoubled
local base = require("modules/helpers").base
local applied = require("modules/helpers").applied
local bump = require("modules/helpers").bump
local Ratio = require("modules/core").Ratio
local share = require("modules/core").share
local ratioOf = require("modules/core").ratioOf
local Spot = require("modules/state").Spot
local Tag = require("modules/state").Tag
local Both = require("modules/state").Both
local Wheel = require("modules/parts/regex").Wheel
local describe = require("modules/machine").describe
local garage = require("modules/garage").garage
local isMagic = require("modules/garage/marks").isMagic

---@type integer
local base2

---@class modules.Engine
---@field name string

---@class modules.Engine.type: temper.Type
---@operator call: modules.Engine
local Engine = temper.type("modules.Engine")

---@param this modules.Engine
---@param name string
function Engine.constructor(this, name)
  this.name = name
end

---@param n integer
---@return integer
local function sum(n)
  return temper.int32_add(temper.int32_add(twice(n), base), base2)
end

---@param n integer
---@return integer
local function ruled(n)
  ---@param x integer
  ---@return integer
  local function rule(x)
    return x + 3 > 2147483647 and x + 3 - 4294967296 or x + 3
  end
  return applied(rule, n)
end

---@class modules.Applies
---@field apply fun(self: modules.Applies, f: fun(arg0: string): string): string

---@class modules.Applies.type: temper.Type
local Applies = temper.type("modules.Applies")

---@class modules.On
---@field apply fun(self: modules.On, f: any): string

---@class modules.On.type: temper.Type
local On = temper.type("modules.On")

---@class modules.Again: modules.On
---@field apply fun(self: modules.Again, f: fun(arg0: string): string): string

---@class modules.Again.type: temper.Type
local Again = temper.type("modules.Again", On)

---@class modules.Plainly: modules.On

---@class modules.Plainly.type: temper.Type
local Plainly = temper.type("modules.Plainly", On)

---@class modules.Steps
---@field apply fun(self: modules.Steps, f: fun(arg0: string): string): string

---@class modules.Steps.type: temper.Type
local Steps = temper.type("modules.Steps")

---@class modules.Paired: modules.Steps, modules.On
---@field s string
---@field apply fun(self: modules.Paired, f: fun(arg0: string): string): string

---@class modules.Paired.type: temper.Type
---@operator call: modules.Paired
local Paired = temper.type("modules.Paired", Steps, On)

---@param this modules.Paired
---@param s string
function Paired.constructor(this, s)
  this.s = s
end

---@param this modules.Paired
---@param f fun(arg0: string): string
---@return string
function Paired.methods.apply(this, f)
  return f(this.s)
end

---@param a modules.Applies
---@return string
local function viaApplies(a)
  return a:apply(function(x) return x .. "1" end)
end

---@param a modules.Steps
---@return string
local function viaSteps(a)
  return a:apply(function(x) return x .. "2" end)
end

---@generic T
---@param a modules.On
---@param f T
---@return string
local function viaOn(a, f)
  return a:apply(f)
end

---@param a modules.Again
---@return string
local function viaAgain(a)
  return a:apply(function(x) return x .. "3" end)
end

---@param a modules.Plainly
---@return string
local function viaPlainly(a)
  return a:apply(function(x) return x .. "4" end)
end

local bytes = "\001\002\003"
local calls2 = require("modules/helpers").calls
base2 = 1
temper.log(greet("modules"))
temper.log("sum " .. sum(3))
temper.log("share " .. share(7, 2) .. " " .. intDoubled(21))
temper.log(Engine("own").name .. ", " .. describe())
bump()
bump()
temper.log("calls " .. calls2)
temper.log("calls now " .. bump())
temper.log("ruled " .. ruled(4))
local half = Ratio(1, 2)
local value = tostring(half:eq(Ratio(2, 4))) .. " "
local left = ratioOf(3, 6)
local string_ = value .. tostring(not temper.is_null(left) and (left --[[@as modules.core.Ratio]]):eq(half)) .. " "
local left2 = half
local right = ratioOf(1, 0)
temper.log(string_ .. tostring(not (not temper.is_null(right) and left2:eq(right --[[@as modules.core.Ratio]]))))
local tripled = function(x) return x .. "t" end
local paired = Paired("a")
local added = paired:apply(function(x) return x .. "5" end)
temper.log("paired " .. viaSteps(paired) .. " " .. viaOn(paired, tripled) .. " " .. paired:apply(tripled) .. " " .. added)
local spread = Spot(1, 2)
local moved = Spot(spread.x, 5)
local spread2 = Tag("t")
local tag = Tag(spread2.name, 3)
local spread3 = Both(temper.null, "b")
local both = Both(spread3.first, "c")
local subject = tag.name
local subject2 = both.first
local subject3 = both.second
local names = (temper.is_null(subject) and "-" or (subject --[[@as string]])) .. " " .. (temper.is_null(subject2) and "-" or (subject2 --[[@as string]])) .. " " .. (temper.is_null(subject3) and "-" or (subject3 --[[@as string]]))
temper.log("spot " .. moved.x .. " " .. moved.y .. " " .. names .. " " .. tag:with(1))
temper.log(garage())
temper.log(Wheel():spokes() .. " " .. tostring(isMagic(bytes)))

return {
  sum = sum,
  ruled = ruled,
  Applies = Applies,
  On = On,
  Again = Again,
  Plainly = Plainly,
  Steps = Steps,
  Paired = Paired,
  viaApplies = viaApplies,
  viaSteps = viaSteps,
  viaOn = viaOn,
  viaAgain = viaAgain,
  viaPlainly = viaPlainly,
}
