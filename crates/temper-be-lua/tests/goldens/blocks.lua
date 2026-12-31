local temper = require("temper-core")

---@return integer
local function helper()
  return 1
end

---@return integer
local function shadowed()
  local t = 0
  do
    local helper2 = 5
    t = t + helper2 < -2147483648 and t + helper2 + 4294967296 or (t + helper2 > 2147483647 and t + helper2 - 4294967296 or t + helper2)
  end
  return temper.int32_add(t, helper())
end

---@return string
local function redeclared()
  local s = ""
  do
    local x = 1
    s = s .. (x + 1 > 2147483647 and x + 1 - 4294967296 or x + 1)
  end
  do
    local x = "a"
    s = s .. x .. "b"
  end
  return s
end

---@param n integer
---@return integer
local function chain(n)
  ---@type integer
  local d
  if n == 0 then
    d = 10
  elseif n == 1 then
    d = 11
  else
    d = 12
  end
  return d + n < -2147483648 and d + n + 4294967296 or (d + n > 2147483647 and d + n - 4294967296 or d + n)
end

---@param n integer
---@return integer
local function again(n)
  ---@type integer
  local d
  if n > 0 then
    d = n
  else
    d = temper.int32_unm(n)
  end
  d = d + 1 > 2147483647 and d + 1 - 4294967296 or d + 1
  return d
end

---@param n integer
---@return integer
local function partial(n)
  local total = 0
  ---@type integer
  local d
  if n > 0 then
    d = n
    total = total + d < -2147483648 and total + d + 4294967296 or (total + d > 2147483647 and total + d - 4294967296 or total + d)
  else
    temper.log("none")
  end
  return total
end

---@param n integer
---@return integer
local function unset(n)
  ---@type integer
  local d
  if n > 0 then
    d = temper.int32_mul(n, 2)
  else
    temper.log("unset")
  end
  return n
end

temper.log("shadowed " .. shadowed())
temper.log("redeclared " .. redeclared())
temper.log("chain " .. chain(0) .. " " .. chain(1) .. " " .. chain(2))
temper.log("again " .. again(2) .. " " .. again(-3))
temper.log("partial " .. partial(2) .. " " .. partial(0))
temper.log("unset " .. unset(3) .. " " .. unset(0))

return {}
