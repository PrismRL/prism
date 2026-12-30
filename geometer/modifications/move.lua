--- @class MoveModification : Modification
--- @field actor Actor
--- @field position Vector2
local MoveModification = geometer.Modification:extend "MoveModification"

---@param actor Actor
---@param position Vector2
function MoveModification:__new(actor, position)
   self.actor = actor
   self.position = position
end

--- @param attachable SpectrumAttachable
function MoveModification:execute(attachable)
   self:moveActor(attachable, self.actor, self.position)
end

return MoveModification
