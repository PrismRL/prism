--- @module "ennui"
local ennui = geometer.require("ennui")
local DockSpace = ennui.Widgets.Dockspace
local DockableWindow = ennui.Widgets.Dockablewindow
local StackPanel = ennui.Widgets.Stackpanel
local HorizontalStackPanel = ennui.Widgets.Horizontalstackpanel
local Text = ennui.Widgets.Text
local RadioButton = ennui.Widgets.Radiobutton
local Checkbox = ennui.Widgets.Checkbox
local Dropdown = ennui.Widgets.Dropdown
local ComboBox = ennui.Widgets.Combobox
local Image = ennui.Widgets.Image
local Slider = ennui.Widgets.Slider
local TreeView = ennui.Widgets.Treeview
local TreeViewNode = ennui.Widgets.Treeviewnode

--- @module "geometer.widgets.quad"
local Quad = geometer.require("widgets.quad")
--- @module "geometer.widgets.canvas"
local Canvas = geometer.require("widgets.canvas")

--- @return Placeable[]
local function initialElements()
   local t = {}
   for name, cellFactory in pairs(prism.cells) do
      table.insert(t, { label = name, value = { entity = cellFactory(), factory = cellFactory } })
   end

   for name, actorFactory in pairs(prism.actors) do
      table.insert(t, { label = name, value = { entity = actorFactory(), factory = actorFactory } })
   end

   return t
end

--- @param editor Editor
return function(editor)
   --- @module "widgets.quad"

   local host = ennui.Widgets.Host():setSize(love.graphics.getDimensions())

   local dockSpace = DockSpace():setPosition(0, 0):setSize(ennui.Size.fill(), ennui.Size.fill())

   host:addChild(dockSpace)

   local editorWindow = DockableWindow()
      :setTitle("Editor")
      :setSize(ennui.Size.auto(), ennui.Size.auto())
      :setDockSpace(dockSpace)

   local levelWindow = DockableWindow()
      :setTitle("Level")
      :setSize(ennui.Size.auto(), ennui.Size.auto())
      :setDockSpace(dockSpace)

   levelWindow:setContent(Canvas(editor):setSize(250, 400):setPosition(400, 50))

   local editorPanel =
      StackPanel():setSpacing(8):setPadding(8):setSize(ennui.Size.fill(), ennui.Size.fill())

   editorWindow:setContent(editorPanel)

   local propertiesWindow = DockableWindow()
      :setTitle("Inspector")
      :setSize(ennui.Size.auto(), ennui.Size.auto())
      :setDockSpace(dockSpace)

   local propertiesPanel =
      StackPanel():setSpacing(8):setPadding(8):setSize(ennui.Size.fill(), ennui.Size.auto())

   local actorToggle = Checkbox("Hide actors"):setChecked(editor.state.props.actorsHidden)
   propertiesPanel:addChild(actorToggle)
   actorToggle:watch("checked", function(checked)
      editor.state.props.actorsHidden = checked
   end)

   local fillToggle = Checkbox("Fill"):setChecked(editor.state.props.fillMode)
   propertiesPanel:addChild(fillToggle)
   fillToggle:watch("checked", function(checked)
      editor.state.props.fillMode = checked
   end)

   propertiesWindow:setContent(propertiesPanel)

   local hierarchyWindow = DockableWindow()
      :setTitle("Entity Picker")
      :setSize(ennui.Size.auto(), ennui.Size.auto())
      :setDockSpace(dockSpace)

   local entities = ComboBox(initialElements())
   entities:watch("selectedIndex", function(index)
      local item = entities:getSelectedItem()
      if item then editor.placeable = item.value end
   end)

   local entitiesPanel = StackPanel():setPadding(4)
   entitiesPanel:addChild(entities)

   hierarchyWindow:setContent(entitiesPanel)

   local consoleWindow = DockableWindow()
      :setTitle("Console")
      :setSize(ennui.Size.auto(), ennui.Size.auto())
      :setDockSpace(dockSpace)

   local consolePanel =
      StackPanel():setSpacing(4):setPadding(8):setSize(ennui.Size.fill(), ennui.Size.auto())

   consolePanel:addChild(Text("[INFO] Application started"):setColor(0.7, 0.9, 0.7))
   consolePanel:addChild(Text("[INFO] Loading assets..."):setColor(0.7, 0.9, 0.7))
   consolePanel:addChild(Text("[WARN] Missing texture"):setColor(1, 0.9, 0.5))
   consolePanel:addChild(Text("[INFO] Scene loaded"):setColor(0.7, 0.9, 0.7))

   consoleWindow:setContent(consolePanel)

   --- @type DockNode
   local dockTree = dockSpace.dockTree

   dockTree:addWidget(editorWindow, false)
   editorWindow.props.isDocked = true

   dockTree:split("horizontal", 0.20)

   dockTree.rightChild:split("vertical", 0.70)
   dockTree.rightChild.leftChild:addWidget(levelWindow, false)
   levelWindow.props.isDocked = true

   dockTree.rightChild.rightChild:addWidget(consoleWindow, false)
   consoleWindow.props.isDocked = true
   dockTree.rightChild.rightChild:setActiveTab(1)

   dockTree.leftChild:addWidget(hierarchyWindow, false)
   dockTree.leftChild:split("vertical", 0.50, true)
   dockTree.leftChild.rightChild:addWidget(propertiesWindow, false)
   propertiesWindow.props.isDocked = true
   hierarchyWindow.props.isDocked = true

   dockSpace:addChild(editorWindow)
   dockSpace:addChild(propertiesWindow)
   dockSpace:addChild(hierarchyWindow)
   dockSpace:addChild(consoleWindow)
   dockSpace:addChild(levelWindow)

   local tools = {
      RadioButton("Pen", "tool", geometer.require "tools.pen"):setSelected(true):setMargin(0, 4),
      RadioButton("Delete", "tool", geometer.require "tools.erase"):setMargin(0, 4),
      RadioButton("Rect", "tool", geometer.require "tools.rect"):setMargin(0, 4),
      RadioButton("Ellipse", "tool", geometer.require "tools.ellipse"):setMargin(0, 4),
      RadioButton("Line", "tool", geometer.require "tools.line"):setMargin(0, 4),
      RadioButton("Fill", "tool", geometer.require "tools.fill"):setMargin(0, 4),
      RadioButton("Select", "tool", geometer.require "tools.select"):setMargin(0, 4),
      RadioButton("Grab", "tool", geometer.require "tools.grab"):setMargin(0, 4),
   }

   local toolPanel = HorizontalStackPanel()
   for _, tool in ipairs(tools) do
      toolPanel:addChild(tool)
   end
   editorPanel:addChild(toolPanel)

   for _, watcher in ipairs(tools) do
      watcher:watch("selected", function(e)
         for _, radio in ipairs(tools) do
            if radio:isSelected() then editor.tool = radio:getValue()() end
         end
      end)
   end

   return host
end
