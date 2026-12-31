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

Test_ = {}

function Test_.test_an_async_block()
  temper.test("an async block", function(test)
    local function fn()
      temper.test_assert(test, temper.int32_add(1, 1) == 2, function() return "not shown" end)
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_a_later_turn()
  temper.test("a later turn", function(test)
    local pb = temper.promisebuilder_constructor()
    local function fn()
      ---@type integer
      local n
      if not temper.pcall(function()
        n = temper.promisebuilder_promise(pb):await()
      end) then
        n = -1
      end
      temper.test_assert(test, n == 1, function() return "later turn got " .. n end)
    end
    temper.async(temper.adapt_generator_fn(fn))
    local function fn3()
      temper.promisebuilder_complete(pb, 1)
    end
    temper.async(temper.adapt_generator_fn(fn3))
  end)
end

function Test_.test_awaits()
  temper.test("awaits", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      if not temper.pcall(function()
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
          if not temper.pcall(function()
            r = broken():await()
          end) then
            r = 5
          end
          do
            local actual = r
            local expected = 5
            temper.test_assert(test, actual == expected, function() return "expected r == (" .. expected .. ") not (" .. actual .. ")" end)
          end
        end
        temper.test_endawaiting(t, false)
      end) then
        temper.test_endawaiting(t, true)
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
      local t_1, t_2, t_3 = temper.pcall(function()
        do
          if soon(1):await() == 1 then
            temper.test_endawaiting(t2, false)
            return nil, "return"
          end
          temper.test_assert(t, false, function() return "unreached" end)
        end
        temper.test_endawaiting(t2, false)
      end)
      if not t_1 then
        temper.test_endawaiting(t2, true)
      elseif t_3 == "return" then
        return
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

function Test_.test_awaits_in_a_loop()
  temper.test("awaits in a loop", function(test)
    local t = test
    temper.test_beginawaiting(t)
    local function fn()
      if not temper.pcall(function()
        do
          local sum = 0
          do
            local i = 0
            while i < 4 do
              local jump
              repeat
                if i == 1 then
                  i = temper.int32_add(i, 1)
                  break
                end
                if i == 3 then
                  jump = "break"
                  break
                end
                ---@type integer
                local k
                if not temper.pcall(function()
                  k = soon(i):await()
                end) then
                  k = -1
                end
                do
                  local actual = k
                  local expected = i
                  temper.test_assert(test, actual == expected, function() return "expected k == (" .. expected .. ") not (" .. actual .. ")" end)
                end
                sum = temper.int32_add(sum, k)
                i = temper.int32_add(i, 1)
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
        temper.test_endawaiting(t, false)
      end) then
        temper.test_endawaiting(t, true)
      end
    end
    temper.async(temper.adapt_generator_fn(fn))
  end)
end

luaunit.LuaUnit.run("--pattern", "^Test_%.", ...)
