local temper = require("temper-core")

---@type async-functions.Doubler
local doubler

---@class async-functions.Port
---@field ask fun(self: async-functions.Port, n: integer): temper.Promise

---@class async-functions.Port.type: temper.Type
local Port = temper.type("async-functions.Port")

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
    if not temper.pcall(function()
      this.calls = temper.int32_add(this.calls, 1)
      if n < 0 then
        temper.bubble()
      end
      local value = temper.int32_mul(n, 2)
      temper.promisebuilder_complete(done, value)
    end) then
      temper.promisebuilder_breakpromise(done)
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
    if not temper.pcall(function()
      local first = port:ask(n):await()
      local value = port:ask(first):await()
      temper.promisebuilder_complete(done, value)
    end) then
      temper.promisebuilder_breakpromise(done)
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
    local t, t_1, t_2 = temper.pcall(function()
      if n == 0 then
        temper.promisebuilder_complete(done, "zero")
        return nil, "return"
      end
      ---@type integer
      local r
      if not temper.pcall(function()
        r = port:ask(n):await()
      end) then
        r = -1
      end
      if r < 0 then
        temper.promisebuilder_complete(done, "failed")
        return nil, "return"
      else
        temper.promisebuilder_complete(done, "got " .. r)
        return nil, "return"
      end
    end)
    if not t then
      temper.promisebuilder_breakpromise(done)
    elseif t_2 == "return" then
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
    local t, t_1, t_2 = temper.pcall(function()
      ---@type integer
      local value
      if temper.instance_of(source, Asked) then
        temper.promisebuilder_complete(done, port:ask((source --[[@as async-functions.Asked]]).n):await())
        return nil, "return"
      else
        value = temper.instance_of(source, Fixed) and (source --[[@as async-functions.Fixed]]).n or error("panic")
      end
      temper.promisebuilder_complete(done, value)
    end)
    if not t then
      temper.promisebuilder_breakpromise(done)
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
    if not temper.pcall(function()
      local sum = 0
      do
        local i = 0
        while i < 4 do
          repeat
            if i == 2 then
              i = temper.int32_add(i, 1)
              break
            end
            local one = port:ask(i):await()
            sum = temper.int32_add(sum, one)
            i = temper.int32_add(i, 1)
          until true
        end
      end
      local value = sum
      temper.promisebuilder_complete(done, value)
    end) then
      temper.promisebuilder_breakpromise(done)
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

doubler = Doubler()

local function fn()
  ---@type integer
  local t
  if not temper.pcall(function()
    t = askTwice(doubler, 3):await()
  end) then
    t = -1
  end
  temper.log("twice " .. t)
  ---@type integer
  local t_1
  if not temper.pcall(function()
    t_1 = askTwice(doubler, -3):await()
  end) then
    t_1 = -1
  end
  temper.log("fails " .. t_1)
  ---@type string
  local t_2
  if not temper.pcall(function()
    t_2 = describe(doubler, 0):await()
  end) then
    t_2 = "?"
  end
  temper.log(t_2)
  ---@type string
  local t_3
  if not temper.pcall(function()
    t_3 = describe(doubler, 1):await()
  end) then
    t_3 = "?"
  end
  temper.log(t_3)
  ---@type string
  local t_4
  if not temper.pcall(function()
    t_4 = describe(doubler, -1):await()
  end) then
    t_4 = "?"
  end
  temper.log(t_4)
  ---@type integer
  local t_5
  if not temper.pcall(function()
    t_5 = read(Asked(5), doubler):await()
  end) then
    t_5 = -1
  end
  temper.log("asked " .. t_5)
  ---@type integer
  local t_6
  if not temper.pcall(function()
    t_6 = read(Fixed(5), doubler):await()
  end) then
    t_6 = -1
  end
  temper.log("fixed " .. t_6)
  ---@type integer
  local t_7
  if not temper.pcall(function()
    t_7 = total(doubler):await()
  end) then
    t_7 = -1
  end
  temper.log("total " .. t_7)
  ---@type string
  local t_8
  if not temper.pcall(function()
    t_8 = later("later"):await()
  end) then
    t_8 = "?"
  end
  temper.log(t_8)
  temper.log("calls " .. doubler.calls)
end

temper.async(temper.adapt_generator_fn(fn))

return { Port = Port, Doubler = Doubler, askTwice = askTwice }
