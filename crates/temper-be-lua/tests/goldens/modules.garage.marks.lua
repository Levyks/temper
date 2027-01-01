---@type string
local magic

---@param bytes string
---@return boolean
local function isMagic(bytes)
  return bytes == magic
end

local bytes = "\001\002\003"
magic = bytes

return { magic = magic, isMagic = isMagic }
