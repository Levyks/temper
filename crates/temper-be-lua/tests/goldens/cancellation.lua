local temper = require("temper-core")
local CancelSource = require("std/cancellation").CancelSource
local CancelToken = require("std/cancellation").CancelToken
local CancelRegistration = require("std/cancellation").CancelRegistration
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
  if not temper.pcall(function()
    token:check()
    t = "goes on"
  end) then
    t = "stops"
  end
  return t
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
  if not temper.pcall(function()
    t = cancellable(temper.promisebuilder_promise(quick), other.token):await()
  end) then
    t = -1
  end
  temper.log("quick " .. t)
  ---@type integer
  local t_1
  if not temper.pcall(function()
    t_1 = cancellable(temper.promisebuilder_promise(stuck), token):await()
  end) then
    t_1 = -1
  end
  temper.log("stuck " .. t_1)
  ---@type integer
  local t_2
  if not temper.pcall(function()
    t_2 = cancellable(temper.promisebuilder_promise(slow), token):await()
  end) then
    t_2 = -1
  end
  temper.log("slow " .. t_2)
end

temper.async(temper.adapt_generator_fn(fn4))

local function fn5()
  temper.promisebuilder_complete(quick, 1)
  ---@type integer
  local got
  if not temper.pcall(function()
    got = temper.promisebuilder_promise(quick):await()
  end) then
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
