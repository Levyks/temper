local temper = require("temper-core")
local tested = require("test-async")["$test"]
local luaunit = require("luaunit")
luaunit.FAILURE_PREFIX = temper.test_failure_prefix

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

luaunit.LuaUnit.run("--pattern", "^Test_%.", ...)
