--- @class MoveModification
local MoveModification = geometer.require "modifications.move"

--- @class GrabTool : Tool
--- @field actor? Actor
local Grab = geometer.Tool:extend "GrabTool"

Grab.dragging = false

function Grab:mouseclicked(editor, level, x, y)
   if not level:inBounds(x, y) then return end
   local actorAt = level:query():at(x, y):first()
   if not actorAt then return end

   self.actor = actorAt
end

--- @param dt number
--- @param editor Editor
function Grab:update(dt, editor, x, y)
   if not editor.attachable:inBounds(x, y) then return end

   if not self.actor then
      local actorAt = editor.attachable:query():at(x, y):first()
      if actorAt then
         love.mouse.setCursor(love.mouse.getSystemCursor("hand"))
      else
         love.mouse.setCursor()
      end
   end
end

--- @param editor Editor
--- @param display Display
function Grab:draw(editor, display, x, y)
   if not self.actor then return end
   local drawable = self.actor:expect(prism.components.Drawable)

   self:drawCell(display, drawable, x, y)
end

function Grab:mousereleased(editor, level, x, y)
   if not self.actor then return end
   local modification = MoveModification(self.actor, prism.Vector2(x, y))
   editor:execute(modification)
   self.actor = nil
end

return Grab
