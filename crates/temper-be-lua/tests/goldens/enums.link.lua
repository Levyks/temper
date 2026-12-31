local temper = require("temper-core")

---@class enums.link.LinkStep
---@field ordinal integer
---@field name string
---@field eq fun(self: enums.link.LinkStep, other: enums.link.LinkStep): boolean
---@field ends boolean

---@class enums.link.LinkStep.type: temper.Type
---@field Wait enums.link.LinkStep
---@field SendTest enums.link.LinkStep
---@field Close enums.link.LinkStep
---@operator call: enums.link.LinkStep
local LinkStep = temper.type("enums.link.LinkStep")

---@param this enums.link.LinkStep
---@param ordinal integer
---@param name string
function LinkStep.constructor(this, ordinal, name)
  this.ordinal = ordinal
  this.name = name
end

---@param this enums.link.LinkStep
---@param other enums.link.LinkStep
---@return boolean
function LinkStep.methods.eq(this, other)
  return this.ordinal == other.ordinal
end

---@param this enums.link.LinkStep
---@return boolean
function LinkStep.get.ends(this)
  return this:eq(LinkStep.Close)
end

---@param code integer
---@return enums.link.LinkStep|temper.Null
function LinkStep.fromCode(code)
  if code == 0 then
    return LinkStep.Wait
  elseif code == 1 then
    return LinkStep.SendTest
  elseif code == 2 then
    return LinkStep.Close
  else
    return temper.null
  end
end

LinkStep.Wait = LinkStep(0, "Wait")
LinkStep.SendTest = LinkStep(1, "SendTest")
LinkStep.Close = LinkStep(2, "Close")

return { LinkStep = LinkStep }
