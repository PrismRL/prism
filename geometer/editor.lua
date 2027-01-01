--- @module "geometer.ennui"
local ennui = geometer.require "ennui"
--- @type Controls
local controls = geometer.require "controls"
--- @module "geometer.tools.pen"
local PenTool = geometer.require "tools.pen"

---@alias Placeable { entity: Entity, factory: fun(): Entity }

---@class Editor : Object
---@field attachable SpectrumAttachable
---@field display Display
---@field camera Camera
---@field active boolean
---@field undoStack Modification[]
---@field redoStack Modification[]
---@field placeable Placeable|nil
---@field filepath string|nil
---@field fileEnabled boolean
---@field keybindsEnabled boolean
local Editor = prism.Object:extend("Geometer")

--- @param display Display
function Editor:__new(attachable, display, fileEnabled)
   self.attachable = attachable
   self.display = display
   local _, cell = next(prism.cells)
   local placeable = { entity = cell(), factory = cell }
   self.placeable = placeable
   self.state = ennui.State({
      -- This doesn't play nicely with ennui's state management
      placeable = placeable,
      fillMode = true,
      actorsHidden = false,
      -- This doesn't play nicely with ennui's state management
      tool = PenTool(),
   })
   self.tool = PenTool()
   self.active = false
   self.fileEnabled = true --fileEnabled or false
   self.keybindsEnabled = true

   --- @module "host"
   local host = geometer.require("host")(self)
   --- @module "ennui.debug"
   self.debugger = geometer.require "ennui.ennui.debug"
   self.debugger:setTargetHost(host)
   -- self.debugger:toggle()
   self.host = host
end

local scaler = math.floor(math.min(love.graphics.getWidth() / 320, love.graphics.getHeight() / 200))
local scale = prism.Vector2(scaler, scaler)

function Editor:isActive()
   return self.active
end

function Editor:startEditing()
   self.active = true

   self.undoStack = {}
   self.redoStack = {}

   self.attachable.debug = false
end

function Editor:getPlaceable()
   return self.placeable
end

function Editor:getTool()
   -- This doesn't play nicely with ennui's state management
   return self.tool
end

function Editor:areActorsHidden()
   return self.state.props.actorsHidden
end

function Editor:getFillMode()
   return self.state.props.fillMode
end

---@param attachable SpectrumAttachable
function Editor:setAttachable(attachable)
   self.attachable = attachable
end

function Editor:update(dt)
   if controls.undo.pressed then
      self:undo()
   elseif controls.redo.pressed then
      self:redo()
   elseif controls.fill.pressed then
      self.state.props.fillMode = not self.state.props.fillMode
   end
   -- elseif controls.copy.pressed then
   --    if self.tool.copy then self.tool:copy(self.attachable) end
   -- elseif controls.paste.pressed then
   --    if self.tool.paste then self.tool:paste(self.attachable) end
   -- end

   self.debugger.host:update(dt)
   self.host:update(dt)
end

--- @param modification Modification
function Editor:execute(modification)
   modification:execute(self.attachable, self)
   table.insert(self.undoStack, modification)
end

function Editor:undo()
   if #self.undoStack == 0 then return end

   local modification = table.remove(self.undoStack, #self.undoStack)
   modification:undo(self.attachable)
   table.insert(self.redoStack, modification)
end

function Editor:redo()
   if #self.redoStack == 0 then return end

   local modification = table.remove(self.redoStack, #self.redoStack)
   modification:execute(self.attachable)
   table.insert(self.undoStack, modification)
end

function Editor:draw()
   self.host:draw()
   self.debugger.host:draw()
   self.debugger:drawOverlay()
end

function Editor:mousereleased(x, y, button)
   if self.debugger.host:mousereleased(x, y, button, false) then return end
   self.host:mousereleased(x, y, button, false)
end

function Editor:mousepressed(x, y, button)
   if self.debugger.host:mousepressed(x, y, button, false) then return end
   self.host:mousepressed(x, y, button, false)
end

function Editor:mousemoved(x, y, dx, dy, istouch)
   if self.debugger.host:mousemoved(x, y, dx, dy, istouch) then return end
   self.host:mousemoved(x, y, dx, dy, false)
   if love.mouse.isDown(2) then
   end
end

function Editor:textinput(text)
   self.host:textinput(text)
end

function Editor:keypressed(key, scancode, isRepeat)
   self.host:keypressed(key, scancode, isRepeat)
end

function Editor:keyreleased(key, scancode)
   self.host:keyreleased(key, scancode)
end

function Editor:wheelmoved(dx, dy)
   self.debugger.host:wheelmoved(dx, dy)
   self.host:wheelmoved(dx, dy)
end

function Editor:resize(w, h)
   self.host:setSize(w, h)
end

return Editor
