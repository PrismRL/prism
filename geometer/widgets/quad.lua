--- @module "ennui"
local ennui = geometer.require "ennui"

---@class QuadWidget : Image
---@overload fun(image: love.Texture, quad: love.Quad): QuadWidget
local Quad = {}
Quad.__index = Quad
setmetatable(Quad, {
   __index = ennui.Widgets.Image,
   __call = function(class, ...)
      return class.new(...)
   end,
})

function Quad.new(image, quad)
   local self = setmetatable(ennui.Widgets.Image(image), Quad) ---@cast self QuadWidget
   self:addProperty("quad", quad)
   return self
end

---Get drawable dimensions
---@return number width
---@return number height
function Quad:getDrawableSize()
   if not self.props.image or not self.props.quad then return 0, 0 end

   local _, _, width, height = self.props.quad:getViewport()

   return width * self.props.scaleX, height * self.props.scaleY
end

---Render the image
function Quad:onRender()
   if not self.props.image or not self.props.quad then return end

   love.graphics.setColor(self.props.color)

   local renderX = self.x + self.padding.left
   local renderY = self.y + self.padding.top
   local availableWidth = self.width - self.padding.left - self.padding.right
   local availableHeight = self.height - self.padding.top - self.padding.bottom

   local drawableWidth, drawableHeight = self:getDrawableSize()

   local scaleToFit = math.min(availableWidth / drawableWidth, availableHeight / drawableHeight)

   local finalScaleX = self.props.scaleX * scaleToFit
   local finalScaleY = self.props.scaleY * scaleToFit

   local scaledWidth = drawableWidth * scaleToFit
   local scaledHeight = drawableHeight * scaleToFit
   renderX = renderX + (availableWidth - scaledWidth) / 2
   renderY = renderY + (availableHeight - scaledHeight) / 2

   love.graphics.draw(
      self.props.image,
      self.props.quad,
      renderX,
      renderY,
      0,
      finalScaleX,
      finalScaleY
   )
end

return Quad
