local temper = require("temper-core")

---@type async-functions.Doubler
local doubler

---@class async-functions.Port
---@field ask fun(self: async-functions.Port, n: integer): temper.Promise

---@class async-functions.Port.type: temper.Type
local Port = temper.type("async-functions.Port")

---@class async-functions.AskError
---@field message string
---@field cause any

---@class async-functions.AskError.type: temper.Type
local AskError = temper.error_type("async-functions.AskError")

---@class async-functions.Negative: async-functions.AskError
---@field n integer
---@field message string

---@class async-functions.Negative.type: temper.Type
---@operator call: async-functions.Negative
local Negative = temper.type("async-functions.Negative", AskError)

---@param this async-functions.Negative
---@param n integer
function Negative.constructor(this, n)
  this.n = n
end

---@param this async-functions.Negative
---@return string
function Negative.get.message(this)
  return "negative (n: " .. this.n .. ")"
end

---@class async-functions.Doubler: async-functions.Port
---@field calls integer
---@field ask fun(self: async-functions.Doubler, n: integer): temper.Promise

---@class async-functions.Doubler.type: temper.Type
---@operator call: async-functions.Doubler
local Doubler = temper.type("async-functions.Doubler", Port)

---@param this async-functions.Doubler
function Doubler.constructor(this)
  this.calls = 0
end

---@param this async-functions.Doubler
---@param n integer
---@return temper.Promise
function Doubler.methods.ask(this, n)
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, e = temper.catch(function()
      this.calls = temper.int32_add(this.calls, 1)
      if n < 0 then
        error(Negative(n))
      end
      local value = temper.int32_mul(n, 2)
      temper.promisebuilder_complete(done, value)
    end, Negative)
    if not t then
      temper.promisebuilder_breakwith(done, e)
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param port async-functions.Port
---@param n integer
---@return temper.Promise
local function askTwice(port, n)
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, e = temper.catch(function()
      local first = port:ask(n):await()
      local value = port:ask(first):await()
      temper.promisebuilder_complete(done, value)
    end, temper.BrokenPromise)
    if not t then
      temper.promisebuilder_breakwith(done, e)
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param port async-functions.Port
---@param n integer
---@return temper.Promise
local function describe(port, n)
  local done = temper.promisebuilder_constructor()
  local function fn()
    if n == 0 then
      temper.promisebuilder_complete(done, "zero")
      return
    end
    ---@type integer
    local r
    if not temper.catch(function()
      r = port:ask(n):await()
    end, temper.BrokenPromise) then
      r = -1
    end
    if r < 0 then
      temper.promisebuilder_complete(done, "failed")
      return
    else
      temper.promisebuilder_complete(done, "got " .. r)
      return
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@class async-functions.Source

---@class async-functions.Source.type: temper.Type
local Source = temper.type("async-functions.Source")

---@class async-functions.Fixed: async-functions.Source
---@field n integer

---@class async-functions.Fixed.type: temper.Type
---@operator call: async-functions.Fixed
local Fixed = temper.type("async-functions.Fixed", Source)

---@param this async-functions.Fixed
---@param n integer
function Fixed.constructor(this, n)
  this.n = n
end

---@class async-functions.Asked: async-functions.Source
---@field n integer

---@class async-functions.Asked.type: temper.Type
---@operator call: async-functions.Asked
local Asked = temper.type("async-functions.Asked", Source)

---@param this async-functions.Asked
---@param n integer
function Asked.constructor(this, n)
  this.n = n
end

---@param source async-functions.Source
---@param port async-functions.Port
---@return temper.Promise
local function read(source, port)
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, t_1, t_2 = temper.catch(function()
      ---@type integer
      local value
      if temper.instance_of(source, Asked) then
        temper.promisebuilder_complete(done, port:ask((source --[[@as async-functions.Asked]]).n):await())
        return nil, "return"
      else
        value = temper.instance_of(source, Fixed) and (source --[[@as async-functions.Fixed]]).n or error("panic")
      end
      temper.promisebuilder_complete(done, value)
    end, temper.BrokenPromise)
    if not t then
      local e = t_1
      temper.promisebuilder_breakwith(done, e)
    elseif t_2 == "return" then
      return
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param port async-functions.Port
---@return temper.Promise
local function total(port)
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, e = temper.catch(function()
      local sum = 0
      do
        local i = 0
        while i < 4 do
          repeat
            if i == 2 then
              i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
              break
            end
            local one = port:ask(i):await()
            sum = sum + one < -2147483648 and sum + one + 4294967296 or (sum + one > 2147483647 and sum + one - 4294967296 or sum + one)
            i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
          until true
        end
      end
      local value = sum
      temper.promisebuilder_complete(done, value)
    end, temper.BrokenPromise)
    if not t then
      temper.promisebuilder_breakwith(done, e)
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@generic T
---@param x T
---@return temper.Promise
local function later(x)
  local done = temper.promisebuilder_constructor()
  local function fn()
    local value = x
    temper.promisebuilder_complete(done, value)
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param port async-functions.Port
---@return temper.Promise
local function deep(port)
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, e = temper.catch(function()
      local value = askTwice(port, -7):await()
      temper.promisebuilder_complete(done, value)
    end, temper.BrokenPromise)
    if not t then
      temper.promisebuilder_breakwith(done, e)
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param n integer
---@return integer
local function half(n)
  if n < 0 then
    error(Negative(n))
  end
  return temper.int32_div(n, 2)
end

---@param n integer
---@return temper.Promise
local function halved(n)
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, e = temper.catch(function()
      local value = half(n)
      temper.promisebuilder_complete(done, value)
    end, Negative)
    if not t then
      temper.promisebuilder_breakwith(done, e)
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@return temper.Promise
local function broken()
  local done = temper.promisebuilder_constructor()
  temper.promisebuilder_breakpromise(done)
  return temper.promisebuilder_promise(done)
end

---@return temper.Promise
local function through()
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, e = temper.catch(function()
      local value = broken():await()
      temper.promisebuilder_complete(done, value)
    end, temper.BrokenPromise)
    if not t then
      temper.promisebuilder_breakwith(done, e)
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param e temper.BrokenPromise
---@return string
local function why(e)
  local cause = temper.error_cause(e)
  if not temper.is_null(cause) and temper.instance_of(cause --[[@as any]], Negative) then
    return "negative " .. (cause --[[@as async-functions.Negative]]).n
  else
    local subject = temper.is_null(cause) and temper.null or temper.error_message(cause --[[@as any]])
    if temper.is_null(subject) then
      return "none"
    else
      return subject --[[@as string]]
    end
  end
end

---@param p temper.Promise
---@return temper.Promise
local function explain(p)
  local done = temper.promisebuilder_constructor()
  local function fn()
    ---@type string
    local value
    local t, e = temper.catch(function()
      value = "gave " .. p:await()
    end, temper.BrokenPromise)
    if not t then
      value = why(e)
    end
    temper.promisebuilder_complete(done, value)
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param port async-functions.Port
---@param n integer
---@return temper.Promise
local function search(port, n)
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, t_1, t_2 = temper.catch(function()
      do
        local i = 1
        while i < 3 do
          local got = port:ask(i):await()
          if got == n then
            temper.promisebuilder_complete(done, { i })
            return nil, "return"
          end
          i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
        end
      end
      error(Negative(temper.int32_unm(n)))
    end, temper.CoreError, AskError)
    if not t then
      local e = t_1
      temper.promisebuilder_breakwith(done, e)
    elseif t_2 == "return" then
      return
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param n integer
---@return integer[]
local function sure(n)
  if n > 0 then
    return { n }
  end
  error(Negative(n))
end

---@param port async-functions.Port
---@param n integer
---@return temper.Promise
local function found(port, n)
  local done = temper.promisebuilder_constructor()
  local function fn()
    ---@type integer
    local value
    local t, e = temper.catch(function()
      value = temper.list_length(search(port, n):await())
    end, temper.BrokenPromise)
    if not t then
      local cause = temper.error_cause(e)
      value = not temper.is_null(cause) and temper.instance_of(cause --[[@as any]], Negative) and (cause --[[@as async-functions.Negative]]).n or 0
    end
    temper.promisebuilder_complete(done, value)
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

doubler = Doubler()

local function fn()
  ---@type integer
  local t
  if not temper.catch(function()
    t = askTwice(doubler, 3):await()
  end, temper.BrokenPromise) then
    t = -1
  end
  temper.log("twice " .. t)
  ---@type integer
  local t_1
  if not temper.catch(function()
    t_1 = askTwice(doubler, -3):await()
  end, temper.BrokenPromise) then
    t_1 = -1
  end
  temper.log("fails " .. t_1)
  ---@type string
  local t_2
  if not temper.catch(function()
    t_2 = describe(doubler, 0):await()
  end, temper.BrokenPromise) then
    t_2 = "?"
  end
  temper.log(t_2)
  ---@type string
  local t_3
  if not temper.catch(function()
    t_3 = describe(doubler, 1):await()
  end, temper.BrokenPromise) then
    t_3 = "?"
  end
  temper.log(t_3)
  ---@type string
  local t_4
  if not temper.catch(function()
    t_4 = describe(doubler, -1):await()
  end, temper.BrokenPromise) then
    t_4 = "?"
  end
  temper.log(t_4)
  ---@type integer
  local t_5
  if not temper.catch(function()
    t_5 = read(Asked(5), doubler):await()
  end, temper.BrokenPromise) then
    t_5 = -1
  end
  temper.log("asked " .. t_5)
  ---@type integer
  local t_6
  if not temper.catch(function()
    t_6 = read(Fixed(5), doubler):await()
  end, temper.BrokenPromise) then
    t_6 = -1
  end
  temper.log("fixed " .. t_6)
  ---@type integer
  local t_7
  if not temper.catch(function()
    t_7 = total(doubler):await()
  end, temper.BrokenPromise) then
    t_7 = -1
  end
  temper.log("total " .. t_7)
  ---@type string
  local t_8
  if not temper.catch(function()
    t_8 = later("later"):await()
  end, temper.BrokenPromise) then
    t_8 = "?"
  end
  temper.log(t_8)
  temper.log("calls " .. doubler.calls)
  ---@type string
  local t_9
  if not temper.catch(function()
    t_9 = explain(doubler:ask(4)):await()
  end, temper.BrokenPromise) then
    t_9 = "?"
  end
  temper.log(t_9)
  ---@type string
  local t_10
  if not temper.catch(function()
    t_10 = explain(deep(doubler)):await()
  end, temper.BrokenPromise) then
    t_10 = "?"
  end
  temper.log(t_10)
  ---@type string
  local t_11
  if not temper.catch(function()
    t_11 = explain(halved(-5)):await()
  end, temper.BrokenPromise) then
    t_11 = "?"
  end
  temper.log(t_11)
  ---@type string
  local t_12
  if not temper.catch(function()
    t_12 = explain(broken()):await()
  end, temper.BrokenPromise) then
    t_12 = "?"
  end
  temper.log(t_12)
  ---@type string
  local t_13
  if not temper.catch(function()
    t_13 = explain(through()):await()
  end, temper.BrokenPromise) then
    t_13 = "?"
  end
  temper.log(t_13)
  ---@type integer
  local t_14
  if not temper.catch(function()
    t_14 = found(doubler, 4):await()
  end, temper.BrokenPromise) then
    t_14 = 0
  end
  temper.log("found " .. t_14)
  ---@type integer
  local t_15
  if not temper.catch(function()
    t_15 = found(doubler, 5):await()
  end, temper.BrokenPromise) then
    t_15 = 0
  end
  temper.log("found " .. t_15)
  ---@type integer[]
  local t_16
  if not temper.catch(function()
    t_16 = sure(2)
  end, Negative) then
    t_16 = {}
  end
  local string_ = "sure " .. temper.list_length(t_16) .. " "
  ---@type integer[]
  local t_17
  if not temper.catch(function()
    t_17 = sure(-2)
  end, Negative) then
    t_17 = {}
  end
  temper.log(string_ .. temper.list_length(t_17))
end

temper.async(temper.adapt_generator_fn(fn))

return {
  Port = Port,
  AskError = AskError,
  Negative = Negative,
  Doubler = Doubler,
  askTwice = askTwice,
}
