local temper = require("temper-core")
local CancelSource = require("std/cancellation").CancelSource
local CancelToken = require("std/cancellation").CancelToken
local CancelRegistration = require("std/cancellation").CancelRegistration
local Cancelled = require("std/cancellation").Cancelled
local cancellable = require("std/cancellation").cancellable

---@type std.cancellation.CancelSource
local source
---@type std.cancellation.CancelToken
local token
---@type temper.PromiseBuilder
local quick
---@type temper.PromiseBuilder
local slow
---@type temper.PromiseBuilder
local stuck
---@type std.cancellation.CancelSource
local other

---@param token std.cancellation.CancelToken
---@return string
local function checked(token)
  ---@type string
  local t
  local t_1, e = temper.catch(function()
    token:check()
    t = "goes on"
  end, Cancelled)
  if not t_1 then
    t = "stops: " .. temper.error_message(e)
  end
  return t
end

---@class cancellation.PortError
---@field message string
---@field cause any

---@class cancellation.PortError.type: temper.Type
local PortError = temper.error_type("cancellation.PortError")

---@class cancellation.PortLost: cancellation.PortError
---@field port integer
---@field message string

---@class cancellation.PortLost.type: temper.Type
---@operator call: cancellation.PortLost
local PortLost = temper.type("cancellation.PortLost", PortError)

---@param this cancellation.PortLost
---@param port integer
function PortLost.constructor(this, port)
  this.port = port
end

---@param this cancellation.PortLost
---@return string
function PortLost.get.message(this)
  return "port lost (port: " .. this.port .. ")"
end

---@return temper.Promise
local function lost()
  local done = temper.promisebuilder_constructor()
  local function fn()
    local t, e = temper.catch(function()
      error(PortLost(3))
    end, PortLost)
    if not t then
      temper.promisebuilder_breakwith(done, e)
    end
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

---@param p temper.Promise
---@return temper.Promise
local function why(p)
  local done = temper.promisebuilder_constructor()
  local function fn()
    ---@type string
    local value
    local t, e = temper.catch(function()
      value = "gave " .. p:await()
    end, temper.BrokenPromise)
    if not t then
      local cause = temper.error_cause(e)
      value = not temper.is_null(cause) and temper.instance_of(cause --[[@as any]], Cancelled) and "was cancelled" or (not temper.is_null(cause) and temper.instance_of(cause --[[@as any]], PortLost) and "lost port " .. (cause --[[@as cancellation.PortLost]]).port or "no reason")
    end
    temper.promisebuilder_complete(done, value)
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(done)
end

source = CancelSource()
token = source.token
temper.log("cancelled " .. tostring(token.isCancelled))
token:onCancel(function() temper.log("one") end)
local gone = token:onCancel(function() temper.log("not shown") end)

local function fn3()
  temper.log("three " .. tostring(token.isCancelled))
  token:onCancel(function() temper.log("nested, at once") end)
end

token:onCancel(fn3)
gone:remove()
gone:remove()
temper.log(checked(token))
quick = temper.promisebuilder_constructor()
slow = temper.promisebuilder_constructor()
stuck = temper.promisebuilder_constructor()
other = CancelSource()

local function fn4()
  ---@type integer
  local t
  if not temper.catch(function()
    t = cancellable(temper.promisebuilder_promise(quick), other.token):await()
  end, temper.BrokenPromise) then
    t = -1
  end
  temper.log("quick " .. t)
  ---@type integer
  local t_1
  if not temper.catch(function()
    t_1 = cancellable(temper.promisebuilder_promise(stuck), token):await()
  end, temper.BrokenPromise) then
    t_1 = -1
  end
  temper.log("stuck " .. t_1)
  ---@type integer
  local t_2
  if not temper.catch(function()
    t_2 = cancellable(temper.promisebuilder_promise(slow), token):await()
  end, temper.BrokenPromise) then
    t_2 = -1
  end
  temper.log("slow " .. t_2)
  ---@type string
  local t_3
  if not temper.catch(function()
    t_3 = why(cancellable(temper.promisebuilder_promise(slow), token)):await()
  end, temper.BrokenPromise) then
    t_3 = "?"
  end
  temper.log(t_3)
  ---@type string
  local t_4
  if not temper.catch(function()
    t_4 = why(cancellable(lost(), other.token)):await()
  end, temper.BrokenPromise) then
    t_4 = "?"
  end
  temper.log(t_4)
end

temper.async(temper.adapt_generator_fn(fn4))

local function fn5()
  temper.promisebuilder_complete(quick, 1)
  ---@type integer
  local got
  if not temper.catch(function()
    got = temper.promisebuilder_promise(quick):await()
  end, temper.BrokenPromise) then
    got = 0
  end
  temper.log("got " .. got)
  source:cancel()
  source:cancel()
  temper.log(checked(token))
  token:onCancel(function() temper.log("late, at once") end)
  temper.promisebuilder_complete(slow, 9)
  temper.promisebuilder_complete(stuck, 9)
end

temper.async(temper.adapt_generator_fn(fn5))

return {}
