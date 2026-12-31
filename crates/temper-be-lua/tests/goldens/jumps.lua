local temper = require("temper-core")

---@param n integer
---@return integer
local function search(n)
  local found = -1
  local i = 0
  while i < n do
    local jump
    local j = 0
    while true do
      if j >= n then
        break
      end
      if temper.int32_mul(i, j) == 6 then
        found = temper.int32_add(temper.int32_mul(i, 10), j)
        jump = "break"
        break
      end
      j = j + 1 > 2147483647 and j + 1 - 4294967296 or j + 1
    end
    if jump then
      break
    end
    i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
  end
  return found
end

---@param n integer
---@return integer
local function odds(n)
  local k = 0
  local sum = 0
  repeat
    repeat
      k = k + 1 > 2147483647 and k + 1 - 4294967296 or k + 1
      if temper.band(k, 1) == 0 then
        break
      end
      sum = sum + k < -2147483648 and sum + k + 4294967296 or (sum + k > 2147483647 and sum + k - 4294967296 or sum + k)
    until true
  until k >= n
  return sum
end

---@return integer
local function tally()
  local total = 0
  local i = 0
  while true do
    local jump_scan
    repeat
      i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
      if i == 1 or i == 2 then
        break
      elseif i == 6 then
        jump_scan = "break"
        break
      else
        local step = i + 100 > 2147483647 and i + 100 - 4294967296 or i + 100
        total = total + step < -2147483648 and total + step + 4294967296 or (total + step > 2147483647 and total + step - 4294967296 or total + step)
      end
    until true
    if jump_scan == "break" then
      break
    end
  end
  return total
end

---@param n integer
---@return integer
local function pick(n)
  local r = 0
  if n == 1 then
    local c = 3
    temper.log(tostring(c))
    r = c
  elseif n == 2 then
    local c = 4
    temper.log(tostring(c))
    r = c
  end
  return r
end

temper.log(tostring(search(5)))
temper.log(tostring(odds(9)))
temper.log(tostring(tally()))
local sum = temper.int32_add(temper.int32_add(pick(1), pick(2)), pick(3))
temper.log(tostring(sum))

return {}
