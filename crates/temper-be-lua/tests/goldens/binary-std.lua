local temper = require("temper-core")
local int64_624485 = temper.int64_constructor(624485)
local int64_150 = temper.int64_constructor(150)
local int64_neg1 = temper.int64_constructor(-1)
local int64_0 = temper.int64_constructor(0)
local int64_1 = temper.int64_constructor(1)
local int64_neg2 = temper.int64_constructor(-2)
local int64_2147483647 = temper.int64_constructor(2147483647)
local int64_neg2147483648 = temper.int64_constructor(-2147483648)
local int64_neg9 = temper.int64_constructor(-9)
local int64_4294967295 = temper.int64_constructor(0, 4294967295)
local int64_10 = temper.int64_constructor(10)
local int64_5 = temper.int64_constructor(5)
local BytesReader = require("std/binary").BytesReader
local toBase64 = require("std/binary").toBase64
local BinaryError = require("std/binary").BinaryError
local fromBase64 = require("std/binary").fromBase64
local toHex = require("std/binary").toHex
local fromHex = require("std/binary").fromHex
local fromBase64Url = require("std/binary").fromBase64Url
local toBase64Url = require("std/binary").toBase64Url
local appendUleb128 = require("std/binary").appendUleb128
local appendZigzag = require("std/binary").appendZigzag
local toUnsignedString = require("std/binary").toUnsignedString
local zigzagEncode = require("std/binary").zigzagEncode
local zigzagDecode = require("std/binary").zigzagDecode
local Truncated = require("std/binary").Truncated
local compareUnsigned = require("std/binary").compareUnsigned
local divUnsigned = require("std/binary").divUnsigned
local remUnsigned = require("std/binary").remUnsigned
local toUnsigned64 = require("std/binary").toUnsigned64
local compareUnsigned32 = require("std/binary").compareUnsigned32
local divUnsigned32 = require("std/binary").divUnsigned32
local remUnsigned32 = require("std/binary").remUnsigned32
local toUnsignedString32 = require("std/binary").toUnsignedString32

---@param values integer[]
---@return string
local function bytesOf(values)
  local b = temper.bytesbuilder_constructor()
  do
    local length = temper.list_length(values)
    local i = 0
    while i < length do
      local v = temper.list_get(values, i)
      i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
      temper.bytesbuilder_appendu8(b, v)
    end
  end
  return temper.bytesbuilder_tobytes(b)
end

---@param text string
---@return string
local function hexError(text)
  ---@type string
  local t
  local t_1, e = temper.catch(function()
    t = toHex(fromHex(text))
  end, BinaryError)
  if not t_1 then
    t = temper.error_message(e)
  end
  return t
end

---@param text string
---@return string
local function base64Error(text)
  ---@type string
  local t
  local t_1, e = temper.catch(function()
    t = toHex(fromBase64(text))
  end, BinaryError)
  if not t_1 then
    t = temper.error_message(e)
  end
  return t
end

do
  local n = 0
  while n <= 6 do
    local bytes = temper.bytes_slice("foobar", 0, n)
    local base64 = toBase64(bytes)
    ---@type string
    local back
    if not temper.catch(function()
      back = fromBase64(base64)
    end, BinaryError) then
      back = bytesOf({ 238 })
    end
    local digits = toHex(bytes)
    ---@type string
    local again
    if not temper.catch(function()
      again = fromHex(digits)
    end, BinaryError) then
      again = bytesOf({ 238 })
    end
    temper.log("[" .. base64 .. "] [" .. digits .. "] " .. tostring(back == bytes) .. " " .. tostring(again == bytes))
    n = n + 1 > 2147483647 and n + 1 - 4294967296 or n + 1
  end
end
local foobar = "foobar"
---@type string
local upper
if not temper.catch(function()
  upper = fromHex("666F6F626172")
end, BinaryError) then
  upper = bytesOf({})
end
temper.log(tostring(upper == foobar))
do
  local list = { "Zm9v YmFy", "Zg=", "Zg===", "Zm9vYg==Zg==", "Zh==", "Zm8_", "Z" }
  local length = temper.list_length(list)
  local i3 = 0
  while i3 < length do
    local text = temper.list_get(list, i3)
    i3 = i3 + 1 > 2147483647 and i3 + 1 - 4294967296 or i3 + 1
    ---@type string
    local t
    if not temper.catch(function()
      t = fromBase64(text)
    end, BinaryError) then
      t = bytesOf({})
    end
    temper.log(text .. ": " .. #t)
  end
end
local ff = bytesOf({ 255, 254 })
---@type string
local urlDecoded
if not temper.catch(function()
  urlDecoded = fromBase64Url("__4")
end, BinaryError) then
  urlDecoded = bytesOf({})
end
---@type string
local urlPadded
if not temper.catch(function()
  urlPadded = fromBase64Url("__4=")
end, BinaryError) then
  urlPadded = bytesOf({})
end
temper.log(toBase64(ff) .. " " .. toBase64Url(ff) .. " " .. toHex(urlDecoded) .. " " .. #urlPadded)
---@type string
local odd
if not temper.catch(function()
  odd = fromHex("abc")
end, BinaryError) then
  odd = bytesOf({})
end
---@type string
local spaced
if not temper.catch(function()
  spaced = fromHex("ab cd")
end, BinaryError) then
  spaced = bytesOf({})
end
---@type string
local mixed
if not temper.catch(function()
  mixed = fromHex("ABcd")
end, BinaryError) then
  mixed = bytesOf({})
end
temper.log(#odd .. " " .. #spaced .. " " .. toHex(mixed))
local out = temper.bytesbuilder_constructor()
appendUleb128(out, int64_624485)
appendUleb128(out, int64_150)
appendUleb128(out, int64_neg1)
do
  local list2 = { int64_0, int64_neg1, int64_1, int64_neg2, int64_2147483647, int64_neg2147483648 }
  local length2 = temper.list_length(list2)
  local i4 = 0
  while i4 < length2 do
    local v = temper.list_get(list2, i4)
    i4 = i4 + 1 > 2147483647 and i4 + 1 - 4294967296 or i4 + 1
    appendZigzag(out, v)
  end
end
local varints = temper.bytesbuilder_tobytes(out)
temper.log(toHex(varints))
local reader = BytesReader(varints)
---@type integer
local t_1
if not temper.catch(function()
  t_1 = reader:readUleb128()
end, BinaryError) then
  t_1 = int64_neg9
end
local value = temper.int64_tostring(t_1) .. " "
---@type integer
local t_2
if not temper.catch(function()
  t_2 = reader:readUleb128()
end, BinaryError) then
  t_2 = int64_neg9
end
local string_ = value .. temper.int64_tostring(t_2) .. " "
---@type integer
local t_3
if not temper.catch(function()
  t_3 = reader:readUleb128()
end, BinaryError) then
  t_3 = int64_neg9
end
temper.log(string_ .. toUnsignedString(t_3) .. " " .. reader.position)
local zigzags = temper.stringbuilder_constructor()
do
  local i = 0
  while i < 6 do
    ---@type integer
    local t_4
    if not temper.catch(function()
      t_4 = reader:readZigzag()
    end, BinaryError) then
      t_4 = int64_neg9
    end
    temper.stringbuilder_append(zigzags, " " .. temper.int64_tostring(t_4))
    i = i + 1 > 2147483647 and i + 1 - 4294967296 or i + 1
  end
end
temper.log("zigzag:" .. temper.stringbuilder_tostring(zigzags) .. " " .. reader.remaining)
temper.log(temper.int64_tostring(zigzagEncode(int64_2147483647)) .. " " .. temper.int64_tostring(zigzagEncode(int64_neg2147483648)) .. " " .. temper.int64_tostring(zigzagDecode(int64_4294967295)))
local sixtyFiveBits = temper.bytesbuilder_constructor()
do
  local i2 = 0
  while i2 < 9 do
    temper.bytesbuilder_appendu8(sixtyFiveBits, 128)
    i2 = i2 + 1 > 2147483647 and i2 + 1 - 4294967296 or i2 + 1
  end
end
temper.bytesbuilder_appendu8(sixtyFiveBits, 2)
local tooLong = BytesReader(temper.bytesbuilder_tobytes(sixtyFiveBits))
local truncated = BytesReader(bytesOf({ 1, 229, 142 }), 1)
---@type integer
local t_5
if not temper.catch(function()
  t_5 = tooLong:readUleb128()
end, BinaryError) then
  t_5 = int64_neg9
end
local string_2 = temper.int64_tostring(t_5) .. " " .. tooLong.position .. " "
---@type integer
local t_6
if not temper.catch(function()
  t_6 = truncated:readUleb128()
end, BinaryError) then
  t_6 = int64_neg9
end
temper.log(string_2 .. temper.int64_tostring(t_6) .. " " .. truncated.position)
local r = BytesReader(bytesOf({ 1, 2, 3, 4, 5 }))
---@type integer
local t_7
if not temper.catch(function()
  t_7 = r:readU16Be()
end, Truncated) then
  t_7 = -1
end
local string_5 = t_7 .. " "
---@type integer
local t_8
if not temper.catch(function()
  t_8 = r:readU16Le()
end, Truncated) then
  t_8 = -1
end
local string_4 = string_5 .. t_8 .. " "
---@type integer
local t_9
if not temper.catch(function()
  t_9 = r:readU16Be()
end, Truncated) then
  t_9 = -1
end
local string_3 = string_4 .. t_9 .. " " .. r.position .. " " .. r.remaining .. " "
---@type string
local t_10
if not temper.catch(function()
  t_10 = r:readBytes(1)
end, Truncated) then
  t_10 = bytesOf({})
end
temper.log(string_3 .. toHex(t_10) .. " " .. r.remaining)
local past = BytesReader(bytesOf({ 1 }), 5)
---@type integer
local t_11
if not temper.catch(function()
  t_11 = past:readU8()
end, Truncated) then
  t_11 = -1
end
temper.log(t_11 .. " " .. past.position .. " " .. past.remaining)
temper.log("abc: " .. hexError("abc"))
temper.log("ab cd: " .. hexError("ab cd"))
do
  local list3 = { "Zm9v YmFy", "Z", "Zg", "Zg=", "Zg===", "Zm9v=", "Zg==Zg==", "Zh==", "Zm9=" }
  local length3 = temper.list_length(list3)
  local i5 = 0
  while i5 < length3 do
    local text2 = temper.list_get(list3, i5)
    i5 = i5 + 1 > 2147483647 and i5 + 1 - 4294967296 or i5 + 1
    temper.log(text2 .. ": " .. base64Error(text2))
  end
end
---@type string
local t_12
local t_13, e = temper.catch(function()
  t_12 = toHex(fromBase64Url("Zg=="))
end, BinaryError)
if not t_13 then
  t_12 = temper.error_message(e)
end
temper.log("Zg== as URL: " .. t_12)
local short = BytesReader(bytesOf({ 1, 2, 3, 128 }))
---@type integer
local before
local t_14, failure = temper.catch(function()
  before = short:readU8()
end, Truncated)
if not t_14 then
  error("panic\ncaused by: " .. tostring(failure))
end
---@type string
local reading
local t_15, e2 = temper.catch(function()
  reading = temper.int64_tostring(short:readU32Be())
end, Truncated)
if not t_15 then
  reading = temper.error_message(e2) .. ", " .. e2.needed .. " - " .. e2.available
end
temper.log(reading .. ", at " .. short.position)
local t_16, failure2 = temper.catch(function()
  short:skip(2)
end, Truncated)
if not t_16 then
  error("panic\ncaused by: " .. tostring(failure2))
end
---@type string
local varint
local t_17, e3 = temper.catch(function()
  varint = temper.int64_tostring(short:readUleb128())
end, BinaryError)
if not t_17 then
  varint = temper.instance_of(e3, Truncated) and "cut short: " .. temper.error_message(e3 --[[@as std.binary.Truncated]]) or temper.error_message(e3)
end
temper.log(varint .. ", at " .. short.position)
---@type string
local t_18
local t_19, e4 = temper.catch(function()
  t_18 = temper.int64_tostring(tooLong:readZigzag())
end, BinaryError)
if not t_19 then
  t_18 = temper.error_message(e4)
end
temper.log(t_18 .. ", at " .. tooLong.position)
---@type string
local t_20
local t_21, e5 = temper.catch(function()
  t_20 = tostring(past:readU8())
end, Truncated)
if not t_21 then
  t_20 = temper.error_message(e5)
end
temper.log(t_20)
temper.log(toUnsignedString(int64_neg1) .. " " .. compareUnsigned(int64_neg1, int64_1) .. " " .. compareUnsigned(int64_1, int64_neg1) .. " " .. compareUnsigned(int64_neg2, int64_neg2))
local tenth = divUnsigned(int64_neg1, int64_10)
local lastDigit = remUnsigned(int64_neg1, int64_10)
local byHuge = divUnsigned(int64_neg1, int64_neg2)
local smallByHuge = divUnsigned(int64_5, int64_neg2)
temper.log(temper.int64_tostring(tenth) .. " " .. temper.int64_tostring(lastDigit) .. " " .. temper.int64_tostring(byHuge) .. " " .. temper.int64_tostring(smallByHuge))
local edges = { 0, 1, 2, 9, 10, 65535, 65536, 2147483646, 2147483647, -2147483648, -2147483647, -10, -2, -1 }
local pairs_ = 0
local wrong = 0
do
  local length4 = temper.list_length(edges)
  local i6 = 0
  while i6 < length4 do
    local a = temper.list_get(edges, i6)
    i6 = i6 + 1 > 2147483647 and i6 + 1 - 4294967296 or i6 + 1
    do
      local length5 = temper.list_length(edges)
      local i7 = 0
      while i7 < length5 do
        local b = temper.list_get(edges, i7)
        i7 = i7 + 1 > 2147483647 and i7 + 1 - 4294967296 or i7 + 1
        local wideA = toUnsigned64(a)
        local wideB = toUnsigned64(b)
        local order = wideA < wideB and -1 or (wideA > wideB and 1 or 0)
        if compareUnsigned32(a, b) ~= order then
          wrong = wrong + 1 > 2147483647 and wrong + 1 - 4294967296 or wrong + 1
        end
        if b ~= 0 then
          local quotient = divUnsigned32(a, b)
          local rest = remUnsigned32(a, b)
          if toUnsigned64(quotient) ~= temper.int64_div(wideA, wideB) then
            wrong = wrong + 1 > 2147483647 and wrong + 1 - 4294967296 or wrong + 1
          end
          if toUnsigned64(rest) ~= temper.int64_mod(wideA, wideB) then
            wrong = wrong + 1 > 2147483647 and wrong + 1 - 4294967296 or wrong + 1
          end
        end
        pairs_ = pairs_ + 1 > 2147483647 and pairs_ + 1 - 4294967296 or pairs_ + 1
      end
    end
  end
end
temper.log(pairs_ .. " pairs, " .. wrong .. " wrong")
local shown = temper.listed_join(edges, " ", function(n) return toUnsignedString32(n) end)
temper.log(shown)
temper.log(divUnsigned32(-1, 10) .. " " .. remUnsigned32(-1, 10) .. " " .. divUnsigned32(-1, -2) .. " " .. divUnsigned32(5, -2) .. " " .. temper.int64_tostring(toUnsigned64(-2147483648)))

return {}
