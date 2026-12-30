local EllipseModification = geometer.require "modifications.ellipse"

---@class EllipseTool : Tool
---@field center Vector2
local Ellipse = geometer.Tool:extend "EllipseTool"

function Ellipse:mouseclicked(editor, attachable, x, y)
   if not attachable:inBounds(x, y) then return end

   self.editor = editor
   self.center = prism.Vector2(x, y)
end

---@param editor Editor
function Ellipse:draw(editor, display, cx, cy)
   if not self.center then return end

   local rx, ry = math.abs(self.center.x - cx), math.abs(self.center.y - cy)

   local drawable = self:getDrawable(editor:getPlaceable())

   prism.ellipse(editor:getFillMode() and "fill" or "line", self.center, rx, ry, function(x, y)
      if self.editor.attachable:inBounds(x, y) then self:drawCell(display, drawable, x, y) end
   end)
end

function Ellipse:mousereleased(editor, level, x, y)
   if not self.center then return end

   local rx, ry = math.abs(self.center.x - x), math.abs(self.center.y - y)
   editor:execute(EllipseModification(editor:getPlaceable(), self.center, rx, ry))
   self.center = nil
end

return Ellipse
