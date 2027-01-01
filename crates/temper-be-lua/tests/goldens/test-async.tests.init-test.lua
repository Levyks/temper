local temper = require("temper-core")
local tested = require("test-async")["$test"]
local luaunit = require("luaunit")
luaunit.FAILURE_PREFIX = temper.test_failure_prefix

---@param n integer
---@return temper.Promise
local function soon(n)
  local pb = temper.promisebuilder_constructor()
  local function fn()
    temper.promisebuilder_complete(pb, n)
  end
  temper.async(temper.adapt_generator_fn(fn))
  return temper.promisebuilder_promise(pb)
end

---@return temper.Promise
local function broken()
  local pb = temper.promisebuilder_constructor()
  temper.promisebuilder_breakpromise(pb)
  return temper.promisebuilder_promise(pb)
end

---@class test-async.PortError
---@field message string
---@field cause any

---@class test-async.PortError.type: temper.Type
local PortError = temper.error_type("test-async.PortError")

---@class test-async.PortClosed: test-async.PortError
---@field port integer
---@field message string

---@class test-async.PortClosed.type: temper.Type
---@operator call: test-async.PortClosed
local PortClosed = temper.type("test-async.PortClosed", PortError)

---@param this test-async.PortClosed
---@param port integer
function PortClosed.constructor(this, port)
  this.port = port
end

---@param this test-async.PortClosed
---@return string
function PortClosed.get.message(this)
  return "port closed (port: " .. this.port .. ")"
end

---@param port integer
---@return integer
local function open(port)
  error(PortClosed(port))
end

Test_ = {}

function Test_.test_fails_in_an_async_block()
  temper.test("fails in an async block", function(test)
    local function fn()
      temper.test_assert(test, (1 + 1 > 2147483647 and 1 + 1 - 4294967296 or 1 + 1) == 3, function() return "failed in async" end)
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_passes_in_an_async_block()
  temper.test("passes in an async block", function(test)
    local function fn()
      temper.test_assert(test, (1 + 1 > 2147483647 and 1 + 1 - 4294967296 or 1 + 1) == 2, function() return "not shown" end)
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_fails_in_a_later_turn()
  temper.test("fails in a later turn", function(test)
    local pb = temper.promisebuilder_constructor()
    local function fn()
      ---@type integer
      local n
      if not temper.catch(function()
        n = temper.promisebuilder_promise(pb):await()
      end, temper.BrokenPromise) then
        n = -1
      end
      temper.test_assert(test, n == 2, function() return "later turn got " .. n end)
    end
    temper.async(temper.adapt_generator_fn(fn))
    local function fn3()
      temper.promisebuilder_complete(pb, 1)
    end
    temper.async(temper.adapt_generator_fn(fn3))
  end)
end

function Test_.test_passes_after_a_later_turn()
  temper.test("passes after a later turn", function(test)
    local actual = 1 + 1 > 2147483647 and 1 + 1 - 4294967296 or 1 + 1
    local expected = 2
    temper.test_assert(test, actual == expected, function() return "expected 1 + 1 == (" .. expected .. ") not (" .. actual .. ")" end)
  end)
end

function Test_.test_fails_hard_in_an_async_block()
  temper.test("fails hard in an async block", function(test)
    local function fn()
      temper.test_fail(test, "failed hard in async")
      error("panic")
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_dies_in_an_async_block()
  temper.test("dies in an async block", function(test)
    local function fn()
      error("panic")
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_passes_after()
  temper.test("passes after", function(test)
    local actual = 1 + 1 > 2147483647 and 1 + 1 - 4294967296 or 1 + 1
    local expected = 2
    temper.test_assert(test, actual == expected, function() return "expected 1 + 1 == (" .. expected .. ") not (" .. actual .. ")" end)
  end)
end

function Test_.test_waits_on_nothing()
  temper.test("waits on nothing", function(test)
    local never = temper.promisebuilder_constructor()
    local function fn()
      ---@type integer
      local n
      if not temper.catch(function()
        n = temper.promisebuilder_promise(never):await()
      end, temper.BrokenPromise) then
        n = -1
      end
      temper.test_assert(test, false, function() return "ran " .. n end)
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_own_failure_wins()
  temper.test("own failure wins", function(test)
    temper.test_assert(test, false, function() return "soft failure" end)
    local function fn2()
      temper.test_fail(test, "async failure")
      error("panic")
    end
    temper.async(temper.adapt_generator_fn(fn2))
    local ls = { 1 }
    do
      local actual = temper.list_get(ls, 5)
      local expected = 1
      temper.test_assert(test, actual == expected, function() return "expected ls[5] == (" .. expected .. ") not (" .. actual .. ")" end)
    end
  end)
end

function Test_.test_awaits()
  temper.test("awaits", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      local t_1, e = temper.catch(function()
        do
          local n = soon(1):await()
          do
            local actual = n
            local expected = 1
            temper.test_assert(test, actual == expected, function() return "expected n == (" .. expected .. ") not (" .. actual .. ")" end)
          end
          if soon(n):await() == 1 then
            local actual = soon(2):await()
            local expected = 2
            temper.test_assert(test, actual == expected, function() return "expected await soon(2) == (" .. expected .. ") not (" .. actual .. ")" end)
          else
            temper.test_assert(test, false, function() return "expected false" end)
          end
          ---@type integer
          local r
          if not temper.catch(function()
            r = broken():await()
          end, temper.BrokenPromise) then
            r = 5
          end
          do
            local actual = r
            local expected = 5
            temper.test_assert(test, actual == expected, function() return "expected r == (" .. expected .. ") not (" .. actual .. ")" end)
          end
        end
        temper.test_endawaiting(t, temper.null)
      end, temper.BrokenPromise)
      if not t_1 then
        temper.test_endawaiting(t, temper.error_message(e))
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_returns_after_an_await()
  temper.test("returns after an await", function(t)
    local t2 = t
    temper.test_beginawaiting(t2)
    local function fn()
      local t_1, t_2, t_3 = temper.catch(function()
        do
          if soon(1):await() == 1 then
            temper.test_endawaiting(t2, temper.null)
            return nil, "return"
          end
          temper.test_assert(t, false, function() return "unreached" end)
        end
        temper.test_endawaiting(t2, temper.null)
      end, temper.BrokenPromise)
      if not t_1 then
        local e = t_2
        temper.test_endawaiting(t2, temper.error_message(e))
      elseif t_3 == "return" then
        return
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_returns_in_a_handler()
  temper.test("returns in a handler", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      do
        ---@type integer
        local n
        ---@type integer|temper.Null
        local held = temper.null
        if not temper.catch(function()
          held = soon(1):await()
        end, temper.BrokenPromise) then
        end
        if temper.is_null(held) then
          temper.test_endawaiting(t, temper.null)
          return
        else
          n = held --[[@as integer]]
        end
        ---@type integer
        local m
        ---@type integer|temper.Null
        local held2 = temper.null
        if not temper.catch(function()
          held2 = broken():await()
        end, temper.BrokenPromise) then
        end
        if temper.is_null(held2) then
          temper.test_endawaiting(t, temper.null)
          return
        else
          m = held2 --[[@as integer]]
        end
        temper.test_assert(test, false, function() return "went on " .. n .. " " .. m end)
      end
      temper.test_endawaiting(t, temper.null)
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_awaits_in_a_loop()
  temper.test("awaits in a loop", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      do
        local sum = 0
        do
          local i = 0
          while i < 4 do
            local jump
            repeat
              if i == 1 then
                i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
                break
              end
              if i == 3 then
                jump = "break"
                break
              end
              ---@type integer
              local k
              if not temper.catch(function()
                k = soon(i):await()
              end, temper.BrokenPromise) then
                k = -1
              end
              do
                local actual = k
                local expected = i
                temper.test_assert(test, actual == expected, function() return "expected k == (" .. expected .. ") not (" .. actual .. ")" end)
              end
              sum = sum + k < -2147483648 and sum + k + 4294967296 or (sum + k > 2147483647 and sum + k - 4294967296 or sum + k)
              i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
            until true
            if jump == "break" then
              break
            end
          end
        end
        do
          local actual = sum
          local expected = 2
          temper.test_assert(test, actual == expected, function() return "expected sum == (" .. expected .. ") not (" .. actual .. ")" end)
        end
      end
      temper.test_endawaiting(t, temper.null)
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_fails_after_an_await()
  temper.test("fails after an await", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      local t_1, e = temper.catch(function()
        do
          local n = soon(1):await()
          temper.test_assert(test, n == 2, function() return "own await got " .. n end)
        end
        temper.test_endawaiting(t, temper.null)
      end, temper.BrokenPromise)
      if not t_1 then
        temper.test_endawaiting(t, temper.error_message(e))
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_fails_hard_after_an_await()
  temper.test("fails hard after an await", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      local t_1, e = temper.catch(function()
        do
          local n = soon(1):await()
          temper.test_asserthard(test, n == 2, function() return "own hard got " .. n end)
          temper.test_assert(test, false, function() return "went on" end)
        end
        temper.test_endawaiting(t, temper.null)
      end, temper.BrokenPromise)
      if not t_1 then
        temper.test_endawaiting(t, temper.error_message(e))
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_awaits_a_broken_promise()
  temper.test("awaits a broken promise", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      local t_1, e = temper.catch(function()
        do
          broken():await()
          temper.test_assert(test, false, function() return "went on" end)
        end
        temper.test_endawaiting(t, temper.null)
      end, temper.BrokenPromise)
      if not t_1 then
        temper.test_endawaiting(t, temper.error_message(e))
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_throws_after_an_await()
  temper.test("throws after an await", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      local t_1, e = temper.catch(function()
        do
          local n = soon(1):await()
          open(n)
          temper.test_assert(test, false, function() return "went on" end)
        end
        temper.test_endawaiting(t, temper.null)
      end, temper.CoreError, PortError)
      if not t_1 then
        temper.test_endawaiting(t, temper.error_message(e))
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_never_ends()
  temper.test("never ends", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      local t_1, e = temper.catch(function()
        do
          temper.promisebuilder_promise(temper.promisebuilder_constructor()):await()
          temper.test_assert(test, false, function() return "went on" end)
        end
        temper.test_endawaiting(t, temper.null)
      end, temper.BrokenPromise)
      if not t_1 then
        temper.test_endawaiting(t, temper.error_message(e))
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

luaunit.LuaUnit.run("--pattern", "^Test_%.", ...)
