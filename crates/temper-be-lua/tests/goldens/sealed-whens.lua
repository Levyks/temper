local temper = require("temper-core")

---@class sealed-whens.Shape
---@field size integer

---@class sealed-whens.Shape.type: temper.Type
local Shape = temper.type("sealed-whens.Shape")

---@class sealed-whens.Dot: sealed-whens.Shape
---@field size integer

---@class sealed-whens.Dot.type: temper.Type
---@operator call: sealed-whens.Dot
local Dot = temper.type("sealed-whens.Dot", Shape)

---@param this sealed-whens.Dot
---@param size integer
function Dot.constructor(this, size)
  this.size = size
end

---@class sealed-whens.Line: sealed-whens.Shape
---@field size integer

---@class sealed-whens.Line.type: temper.Type
---@operator call: sealed-whens.Line
local Line = temper.type("sealed-whens.Line", Shape)

---@param this sealed-whens.Line
---@param size integer
function Line.constructor(this, size)
  this.size = size
end

---@param n integer
---@return sealed-whens.Shape
local function shapeOf(n)
  if n > 1 then
    return Line(n)
  else
    return Dot(n)
  end
end

---@param s sealed-whens.Shape
---@return string
local function named(s)
  local name = temper.instance_of(s, Dot) and "dot" or (temper.instance_of(s, Line) and "line" or error("panic"))
  return name
end

---@param s sealed-whens.Shape
---@param t sealed-whens.Shape
---@return string
local function pair(s, t)
  if temper.instance_of(s, Dot) then
    if temper.instance_of(t, Dot) then
      return "dd"
    elseif temper.instance_of(t, Line) then
      return "dl"
    else
      error("panic")
    end
  elseif temper.instance_of(s, Line) then
    return "l"
  else
    error("panic")
  end
end

---@param n integer
---@return integer
local function doubled(n)
  return temper.int32_mul(n, 2)
end

---@param s sealed-whens.Shape
---@param early boolean
---@return integer
local function code(s, early)
  if early then
    return temper.instance_of(s, Dot) and 1 or (temper.instance_of(s, Line) and 2 or error("panic"))
  end
  if s.size > 1 then
    if temper.instance_of(s, Dot) then
      return 10
    elseif temper.instance_of(s, Line) then
      return 20
    else
      error("panic")
    end
  else
    return doubled(temper.instance_of(s, Dot) and 3 or (temper.instance_of(s, Line) and 4 or error("panic")))
  end
end

---@class sealed-whens.Namer
---@field name fun(self: sealed-whens.Namer, s: sealed-whens.Shape): string

---@class sealed-whens.Namer.type: temper.Type
---@operator call: sealed-whens.Namer
local Namer = temper.type("sealed-whens.Namer")

---@param this sealed-whens.Namer
function Namer.constructor(this)
end

---@param this sealed-whens.Namer
---@param s sealed-whens.Shape
---@return string
function Namer.methods.name(this, s)
  if temper.instance_of(s, Dot) then
    return "a dot"
  elseif temper.instance_of(s, Line) then
    return "a line"
  else
    error("panic")
  end
end

---@class sealed-whens.Body

---@class sealed-whens.Body.type: temper.Type
local Body = temper.type("sealed-whens.Body")

---@class sealed-whens.Sheet: sealed-whens.Body

---@class sealed-whens.Sheet.type: temper.Type
---@operator call: sealed-whens.Sheet
local Sheet = temper.type("sealed-whens.Sheet", Body)

---@param this sealed-whens.Sheet
function Sheet.constructor(this)
end

---@class sealed-whens.Wire: sealed-whens.Body

---@class sealed-whens.Wire.type: temper.Type
---@operator call: sealed-whens.Wire
local Wire = temper.type("sealed-whens.Wire", Body)

---@param this sealed-whens.Wire
function Wire.constructor(this)
end

---@class sealed-whens.Solid: sealed-whens.Body

---@class sealed-whens.Solid.type: temper.Type
local Solid = temper.type("sealed-whens.Solid", Body)

---@class sealed-whens.Cube: sealed-whens.Solid

---@class sealed-whens.Cube.type: temper.Type
---@operator call: sealed-whens.Cube
local Cube = temper.type("sealed-whens.Cube", Solid)

---@param this sealed-whens.Cube
function Cube.constructor(this)
end

---@class sealed-whens.Ball: sealed-whens.Solid

---@class sealed-whens.Ball.type: temper.Type
---@operator call: sealed-whens.Ball
local Ball = temper.type("sealed-whens.Ball", Solid)

---@param this sealed-whens.Ball
function Ball.constructor(this)
end

---@param b sealed-whens.Body|temper.Null
---@return string
local function kind(b)
  if temper.is_null(b) then
    return "none"
  elseif temper.instance_of(b --[[@as sealed-whens.Body]], Sheet) or temper.instance_of(b --[[@as sealed-whens.Body]], Wire) then
    return "thin"
  elseif temper.instance_of(b --[[@as sealed-whens.Body]], Cube) then
    return "cube"
  elseif temper.instance_of(b --[[@as sealed-whens.Body]], Ball) then
    return "ball"
  else
    error("panic")
  end
end

---@class sealed-whens.Outcome

---@class sealed-whens.Outcome.type: temper.Type
local Outcome = temper.type("sealed-whens.Outcome")

---@class sealed-whens.Done: sealed-whens.Outcome
---@field value any

---@class sealed-whens.Done.type: temper.Type
---@operator call: sealed-whens.Done
local Done = temper.type("sealed-whens.Done", Outcome)

---@param this sealed-whens.Done
---@param value any
function Done.constructor(this, value)
  this.value = value
end

---@class sealed-whens.Failed: sealed-whens.Outcome
---@field why string

---@class sealed-whens.Failed.type: temper.Type
---@operator call: sealed-whens.Failed
local Failed = temper.type("sealed-whens.Failed", Outcome)

---@param this sealed-whens.Failed
---@param why string
function Failed.constructor(this, why)
  this.why = why
end

---@param o sealed-whens.Outcome
---@return string
local function told(o)
  if temper.instance_of(o, Done) then
    return "done " .. (o --[[@as sealed-whens.Done]]).value
  elseif temper.instance_of(o, Failed) then
    return (o --[[@as sealed-whens.Failed]]).why
  else
    error("panic")
  end
end

local dot = shapeOf(1)
local line = shapeOf(2)
temper.log(named(dot) .. " " .. named(line) .. " " .. pair(dot, line) .. " " .. pair(line, dot))
temper.log(code(line, true) .. " " .. code(dot, false) .. " " .. code(line, false) .. " " .. Namer():name(line))
temper.log(kind(temper.null) .. " " .. kind(Wire()) .. " " .. kind(Cube()) .. " " .. kind(Ball()))
temper.log(told(Done(7)) .. ", " .. told(Failed("failed")))

return {}
