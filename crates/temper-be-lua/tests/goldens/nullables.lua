local temper = require("temper-core")

---@class nullables.Node
---@field value integer
---@field next nullables.Node|temper.Null
---@field last fun(self: nullables.Node): integer

---@class nullables.Node.type: temper.Type
---@operator call: nullables.Node
local Node = temper.type("nullables.Node")

---@param this nullables.Node
---@param value integer
---@param next_ nullables.Node|temper.Null
function Node.constructor(this, value, next_)
  this.value = value
  this.next = next_
end

---@param this nullables.Node
---@return integer
function Node.methods.last(this)
  local n = this.next
  if temper.is_null(n) then
    return this.value
  else
    return (n --[[@as nullables.Node]]):last()
  end
end

---@param x integer|temper.Null
---@return string
local function describe(x)
  if temper.is_null(x) then
    return "none"
  end
  return "some " .. temper.int32_add(x --[[@as integer]], 1)
end

---@param s string|temper.Null
---@return string|temper.Null
local function firstWord(s)
  if not temper.is_null(s) and (s --[[@as string]]) ~= "" then
    return s
  else
    return temper.null
  end
end

---@param a string|temper.Null
---@param b string|temper.Null
---@return boolean
local function same(a, b)
  return a == b
end

---@param a integer|temper.Null
---@param b integer|temper.Null
---@return boolean
local function sameInt(a, b)
  return a == b
end

---@param s string
---@return integer
local function parse(s)
  ---@type integer
  local t
  if not temper.catch(function()
    t = temper.string_toint32(s)
  end, temper.ParseError) then
    t = -1
  end
  return t
end

---@param s string
---@param d integer
---@return integer
local function halved(s, d)
  ---@type integer
  local t
  if not temper.catch(function()
    t = temper.int32_div(temper.string_toint32(s), d)
  end, temper.ParseError) then
    t = -1
  end
  return t
end

---@class nullables.Problem
---@field message string
---@field cause any

---@class nullables.Problem.type: temper.Type
local Problem = temper.error_type("nullables.Problem")

---@class nullables.Negative: nullables.Problem
---@field n integer
---@field message string

---@class nullables.Negative.type: temper.Type
---@operator call: nullables.Negative
local Negative = temper.type("nullables.Negative", Problem)

---@param this nullables.Negative
---@param n integer
function Negative.constructor(this, n)
  this.n = n
end

---@param this nullables.Negative
---@return string
function Negative.get.message(this)
  return "negative (n: " .. this.n .. ")"
end

---@param n integer
---@return integer
local function positive(n)
  if n < 0 then
    error(Negative(n))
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
  end, Negative)
  if not t_1 then
    error("panic\ncaused by: " .. tostring(failure))
  end
  return t
end

---@return integer
local function stops()
  error("panic")
  return 1
end

---@param x integer|temper.Null
---@return integer
local function orZero(x)
  if temper.is_null(x) then
    return 0
  else
    return x --[[@as integer]]
  end
end

---@param n integer
---@param why string|temper.Null
---@return string
local function reason(n, why)
  ---@type string
  local t
  if not temper.catch(function()
    positive(n)
    t = "ok"
  end, Negative) then
    t = temper.is_null(why) and "fails" or (why --[[@as string]])
  end
  return t
end

local function varying()
  ---@type integer|temper.Null
  local maybe = temper.null
  temper.log(tostring(temper.is_null(maybe)))
  maybe = 3
  temper.log(tostring(not temper.is_null(maybe)))
end

---@param present boolean
---@return { key: string, value: integer }|temper.Null
local function pairIf(present)
  if present then
    return temper.pair_constructor("k", 1)
  else
    return temper.null
  end
end

---@class nullables.Reader
---@field position integer
---@field read fun(self: nullables.Reader, n: integer): integer

---@class nullables.Reader.type: temper.Type
---@operator call: nullables.Reader
local Reader = temper.type("nullables.Reader")

---@param this nullables.Reader
---@param position integer
function Reader.constructor(this, position)
  this.position = position
end

---@param this nullables.Reader
---@param n integer
---@return integer
function Reader.methods.read(this, n)
  this.position = temper.int32_add(this.position, 1)
  return positive(n)
end

---@param n integer
---@return integer|temper.Null
local function evenHalf(n)
  temper.log("halving " .. n)
  if temper.int32_mod(n, 2) == 0 then
    return temper.int32_div(n, 2)
  else
    return temper.null
  end
end

---@param n integer
---@return integer
local function both(n)
  evenHalf(n)
  evenHalf(n + 1 > 2147483647 and n + 1 - 4294967296 or n + 1)
  return n
end

temper.log(describe(temper.null))
temper.log(describe(41))
local subject = firstWord("hi")
temper.log(temper.is_null(subject) and "nothing" or (subject --[[@as string]]))
local subject2 = firstWord("")
temper.log(temper.is_null(subject2) and "nothing" or (subject2 --[[@as string]]))
temper.log(tostring(same(temper.null, temper.null)) .. " " .. tostring(same("a", temper.null)) .. " " .. tostring(same(temper.null, "a")) .. " " .. tostring(same("a", "a")))
temper.log(tostring(sameInt(1, 2)) .. " " .. tostring(sameInt(3, 3)) .. " " .. tostring(sameInt(temper.null, 3)))
temper.log(parse("12") .. " " .. parse("x"))
temper.log(halved("12", 2) .. " " .. halved("x", 2))
temper.log(tostring(checked(7)))
temper.log(orZero(temper.null) .. " " .. orZero(5))
varying()
local list = Node(1, Node(2, Node(3, temper.null)))
temper.log(tostring(list:last()))
local tail = list.next
if not temper.is_null(tail) then
  temper.log(tostring((tail --[[@as nullables.Node]]).value))
end
local pair = pairIf(true)
if not temper.is_null(pair) then
  temper.log((pair --[[@as { key: string, value: integer }]]).key .. " " .. (pair --[[@as { key: string, value: integer }]]).value)
end
if not temper.catch(function()
  positive(-1)
end, Negative) then
  temper.log("negative")
end
---@type integer
local fallback
if not temper.catch(function()
  fallback = positive(-2)
end, Negative) then
  fallback = 0
end
temper.log(tostring(fallback))
temper.log(reason(1, temper.null) .. " " .. reason(-1, temper.null) .. " " .. reason(-1, "bad"))
local reader = Reader(0)
local value = reader.position .. " "
---@type integer
local t
if not temper.catch(function()
  t = reader:read(-1)
end, Negative) then
  t = -1
end
local string_ = value .. t .. " " .. reader.position .. " "
---@type integer
local t_1
if not temper.catch(function()
  t_1 = reader:read(4)
end, Negative) then
  t_1 = -1
end
temper.log(string_ .. t_1 .. " " .. reader.position)
evenHalf(3)
evenHalf(4)
temper.log("both " .. both(5))

return {
  Node = Node,
  describe = describe,
  firstWord = firstWord,
  stops = stops,
}
