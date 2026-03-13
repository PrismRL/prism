--- @module "ennui"
local ennui = geometer.require "ennui"

---@class CanvasWidget : Widget
---@field __isDragging boolean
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
   self.__isDragging = false
   self:addProperty("editor", editor)
   self:addProperty("scale", prism.Vector2(1, 1))
   self:setFocusable(true)

   local tdx, tdy = 0, 0
   self:on("mouseReleased", function(_, event)
      --- @cast event MouseEvent
      if event.button == 1 then
         editor.tool:mousereleased(editor, editor.attachable, self:getCellUnderMouse())
      elseif event.button == 2 then
         self.__isDragging = false
      end
   end)

   self:on("mousePressed", function(_, event)
      --- @cast event MouseEvent
      if event.button == 1 then
         editor.tool:mouseclicked(editor, editor.attachable, self:getCellUnderMouse())
      elseif event.button == 2 then
         tdx, tdy = 0, 0
         self.__isDragging = true
      end

      self:focus()
   end)

   self:on("mouseMoved", function(_, event)
      if not self.__isDragging then return end
      --- @cast event MouseEvent
      local display = self.props.editor.display
      tdx, tdy = tdx + event.dx, tdy + event.dy
      local csx, csy = display.cellSize.x, display.cellSize.y
      local drx, dry = math.floor(tdx / csx), math.floor(tdy / csy)
      tdx, tdy = tdx % csx, tdy % csy
      display:moveCamera(drx, dry)
   end)

   return self
end

function Canvas:onMouseWheel(event)
   --- @cast event MouseEvent
   local scale = self.props.scale
   scale.x = math.max(scale.x + event.dy, 1)
   scale.y = math.max(scale.y + event.dy, 1)
end

function Canvas:getCellUnderMouse()
   local renderX = self.x + self.padding.left
   local renderY = self.y + self.padding.top
   local scaleX, scaleY = self.props.scale:decompose()
   local x, y = love.mouse.getPosition()

   --- @type Display
   local display = self.props.editor.display

   return display:getCellUnderMouse((x - renderX) / scaleX, (y - renderY) / scaleY)
end

function Canvas:update(dt)
   self.props.editor.tool:update(dt, self.props.editor, self:getCellUnderMouse())
end

function Canvas:render()
   --- @type Display
   local display = self.props.editor.display

   --- @type Tool
   local tool = self.props.editor.tool

   local renderX = self.x + self.padding.left
   local renderY = self.y + self.padding.top

   love.graphics.push()
   love.graphics.setScissor(renderX, renderY, self.width, self.height)
   love.graphics.translate(renderX, renderY)
   display:clear()
   display:putLevel(self.props.editor.attachable)
   tool:draw(self.props.editor, display, self:getCellUnderMouse())
   love.graphics.scale(self.props.scale:decompose())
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
