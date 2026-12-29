--- @module "ennui"
local ennui = geometer.require "ennui"

--- @class CanvasProps
--- @field editor Editor
--- @field scale Vector2

---@class CanvasWidget : Widget
---@field __isDragging boolean
---@field props CanvasProps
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
         editor:getTool():mousereleased(editor, editor.attachable, self:getCellUnderMouse())
      elseif event.button == 2 then
         self.__isDragging = false
      end
   end)

   self:on("mousePressed", function(_, event)
      --- @cast event MouseEvent
      if event.button == 1 then
         editor:getTool():mouseclicked(editor, editor.attachable, self:getCellUnderMouse())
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
   if event.dy == 0 then return end
   --- @cast event MouseEvent

   local scale = self.props.scale
   local oldScale = { x = scale.x, y = scale.y }

   scale.x = math.max(scale.x + event.dy, 1)
   scale.y = math.max(scale.y + event.dy, 1)

   -- Get the tile under the mouse BEFORE scaling
   local tileX, tileY = self:getCellUnderMouse()

   -- Adjust camera to keep that tile centered under the cursor
   local display = self.props.editor.display

   -- Calculate the translation offset needed due to scale change
   -- For each tile coordinate, multiply by the scale difference
   local scaleDiffX = (scale.x - oldScale.x) * tileX
   local scaleDiffY = (scale.y - oldScale.y) * tileY

   display:moveCamera(scaleDiffX, scaleDiffY)
end

-- function Canvas:onMouseWheel(event)
--    if event.dy == 0 then return end
--    --- @cast event MouseEvent
--
--    local scale = self.props.scale
--    scale.x = math.max(scale.x + event.dy, 1)
--    scale.y = math.max(scale.y + event.dy, 1)
--
--    local x, y = self:getCellUnderMouse()
--    local display = self.props.editor.display
--    display:moveCamera()
-- end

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
   self.props.editor:getTool():update(dt, self.props.editor, self:getCellUnderMouse())
end

function Canvas:render()
   --- @type Display
   local display = self.props.editor.display

   --- @type Tool
   local tool = self.props.editor:getTool()

   local renderX = self.x + self.padding.left
   local renderY = self.y + self.padding.top

   love.graphics.push()
   love.graphics.setScissor(renderX, renderY, self.width, self.height)
   love.graphics.translate(renderX, renderY)
   display:clear()
   if self.props.editor:areActorsHidden() then
      display:putCells(self.props.editor.attachable)
   else
      display:putLevel(self.props.editor.attachable)
   end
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
