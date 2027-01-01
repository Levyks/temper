local temper = require("temper-core")
local LinkStep = require("enums/link").LinkStep

---@class enums.Described
---@field describe fun(self: enums.Described): string

---@class enums.Described.type: temper.Type
local Described = temper.type("enums.Described")

---@class enums.Level: enums.Described
---@field ordinal integer
---@field name string
---@field eq fun(self: enums.Level, other: enums.Level): boolean
---@field next fun(self: enums.Level): enums.Level
---@field describe fun(self: enums.Level): string

---@class enums.Level.type: temper.Type
---@field Low enums.Level
---@field Middle enums.Level
---@field High enums.Level
---@operator call: enums.Level
local Level = temper.type("enums.Level", Described)

---@param this enums.Level
---@param ordinal integer
---@param name string
function Level.constructor(this, ordinal, name)
  this.ordinal = ordinal
  this.name = name
end

---@param this enums.Level
---@param other enums.Level
---@return boolean
function Level.methods.eq(this, other)
  return this.ordinal == other.ordinal
end

---@param this enums.Level
---@return enums.Level
function Level.methods.next(this)
  local subject = this
  if subject:eq(Level.Low) then
    return Level.Middle
  else
    return Level.High
  end
end

---@param this enums.Level
---@return string
function Level.methods.describe(this)
  return "level " .. this.name
end

---@class enums.Word
---@field ordinal integer
---@field name string
---@field eq fun(self: enums.Word, other: enums.Word): boolean

---@class enums.Word.type: temper.Type
---@field None enums.Word
---@field Default enums.Word
---@field True enums.Word
---@field Self enums.Word
---@operator call: enums.Word
local Word = temper.type("enums.Word")

---@param this enums.Word
---@param ordinal integer
---@param name string
function Word.constructor(this, ordinal, name)
  this.ordinal = ordinal
  this.name = name
end

---@param this enums.Word
---@param other enums.Word
---@return boolean
function Word.methods.eq(this, other)
  return this.ordinal == other.ordinal
end

---@param d enums.Described
---@return string
local function say(d)
  return d:describe()
end

---@param a enums.link.LinkStep
---@return string
local function act(a)
  if a:eq(LinkStep.Wait) or a:eq(LinkStep.SendTest) then
    return "keep " .. a.name
  elseif a:eq(LinkStep.Close) then
    return "close"
  else
    error("panic")
  end
end

---@class enums.Side
---@field ordinal integer
---@field name string
---@field eq fun(self: enums.Side, other: enums.Side): boolean

---@class enums.Side.type: temper.Type
---@field Left enums.Side
---@field Right enums.Side
---@operator call: enums.Side
local Side = temper.type("enums.Side")

---@param this enums.Side
---@param ordinal integer
---@param name string
function Side.constructor(this, ordinal, name)
  this.ordinal = ordinal
  this.name = name
end

---@param this enums.Side
---@param other enums.Side
---@return boolean
function Side.methods.eq(this, other)
  return this.ordinal == other.ordinal
end

---@return string
local function local_()
  return Side.Left.name .. " " .. Side.Right.ordinal
end

---@class enums.Gear
---@field ordinal integer
---@field name string
---@field eq fun(self: enums.Gear, other: enums.Gear): boolean

---@class enums.Gear.type: temper.Type
---@field Park enums.Gear
---@field Drive enums.Gear
---@operator call: enums.Gear
local Gear = temper.type("enums.Gear")

---@param this enums.Gear
---@param ordinal integer
---@param name string
function Gear.constructor(this, ordinal, name)
  this.ordinal = ordinal
  this.name = name
end

---@param this enums.Gear
---@param other enums.Gear
---@return boolean
function Gear.methods.eq(this, other)
  return this.ordinal == other.ordinal
end

Level.Low = Level(0, "Low")
Level.Middle = Level(1, "Middle")
Level.High = Level(2, "High")
Word.None = Word(0, "None")
Word.Default = Word(1, "Default")
Word.True = Word(2, "True")
Word.Self = Word(3, "Self")
Side.Left = Side(0, "Left")
Side.Right = Side(1, "Right")
Gear.Park = Gear(0, "Park")
Gear.Drive = Gear(1, "Drive")
local levels = { Level.High, Level.Low }
temper.log(temper.listed_join(levels, " ", function(l) return l.name .. "=" .. l.ordinal end))
temper.log(tostring(temper.list_get(levels, 1):eq(Level.Low)) .. " " .. tostring(temper.list_get(levels, 0):eq(Level.Low)) .. " " .. tostring(not temper.list_get(levels, 0):eq(Level.Low)))
temper.log(say(Level.Low) .. ", " .. say(Level.Low:next()) .. ", " .. say(Level.Middle:next()))
temper.log(act(LinkStep.SendTest) .. " " .. act(LinkStep.Close) .. " " .. tostring(LinkStep.Close.ends) .. " " .. tostring(LinkStep.Wait.ends))
local found = LinkStep.fromCode(1)
local missing = LinkStep.fromCode(9)
temper.log((not temper.is_null(found) and (found --[[@as enums.link.LinkStep]]).name or "?") .. " " .. tostring(temper.is_null(missing)))
temper.log(Word.None.name .. " " .. Word.Default.ordinal .. " " .. tostring(Word.True:eq(Word.Self)) .. " " .. local_())
temper.log(tostring(Gear.Park:eq(Gear.Drive)))

return { Described = Described, Level = Level }
