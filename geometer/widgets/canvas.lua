--- @module "ennui"
local ennui = geometer.require "ennui"

---@class CanvasWidget : Widget
---@overload fun(editor: Editor): CanvasWidget
local Canvas = {}
Canvas.__index = Canvas
setmetatable(Canvas, {
   __index = ennui.Widget,
   __call = function(class, ...)
      return class.new(...)
   end,
})

--- @param editor Editor
function Canvas.new(editor)
   local self = setmetatable(ennui.Widget(), Canvas)
   self:addProperty("editor", editor)
   self:on("mouseReleased", function(_, event)
      editor.tool:mousereleased(editor, editor.attachable, self:getCellUnderMouse())
   end)

   self:on("mousePressed", function(_, event)
      editor.tool:mouseclicked(editor, editor.attachable, self:getCellUnderMouse())
   end)
   return self
end

function Canvas:getCellUnderMouse()
   local renderX = self.x + self.padding.left
   local renderY = self.y + self.padding.top
   local x, y = love.mouse.getPosition()

   --- @type Display
   local display = self.props.editor.display

   return display:getCellUnderMouse(x - renderX, y - renderY)
end

function Canvas:update(dt)
   self.props.editor.tool:update(dt, self.props.editor, self:getCellUnderMouse())
end

function Canvas:render()
   --- @type Display
   local display = self.props.editor.display

   --- @type Tool
   local tool = self.props.editor.tool

   display:setCamera(1, 1)
   local renderX = self.x + self.padding.left
   local renderY = self.y + self.padding.top

   love.graphics.push()
   love.graphics.setScissor(renderX, renderY, self.width, self.height)
   love.graphics.translate(renderX, renderY)
   display:clear()
   display:putLevel(self.props.editor.attachable)
   tool:draw(self.props.editor, display, self:getCellUnderMouse())
   display:draw()
   love.graphics.setScissor()
   love.graphics.pop()
end

function Canvas:onClicked(event)
   -- local cx, cy = self:getCellUnderMouse()
   -- --- @type SpectrumAttachable
   -- local attachable = self.props.editor.attachable
   -- self.props.editor.tool:mouseclicked(self.props.editor, attachable, cx, cy)
end

return Canvas
