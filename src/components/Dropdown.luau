--!strict
--[[
	Dropdown Component
	Searchable dropdown with keyboard navigation using Vide
	Originated from AV stage switcher plugin
]]

local Vide = require(script.Parent.Parent.Packages.Vide)
local Theme = require(script.Parent.Parent.Theme)

local create = Vide.create
local source = Vide.source
local derive = Vide.derive
local spring = Vide.spring
local indexes = Vide.indexes

export type DropdownProps = {
	label: string,
	options: () -> { string },
	value: () -> string?,
	onChange: (value: string) -> (),
	visible: (() -> boolean)?,
}

local function Dropdown(props: DropdownProps): Frame
	local theme = Theme.get()
	local isOpen = source(false)
	local isHovered = source(false)
	local searchText = source("")
	local selectedIndex = source(1)
	local listRef = source(nil :: ScrollingFrame?)
	local textBoxRef = source(nil :: TextBox?)

	local visible = props.visible or function() return true end

	-- Filtered options based on search text
	local filteredOptions = derive(function(): { string }
		local opts = props.options()
		local search = string.lower(searchText())
		if search == "" then
			return opts
		end
		local filtered = {}
		for _, opt in opts do
			if string.find(string.lower(opt), search, 1, true) then
				table.insert(filtered, opt)
			end
		end
		return filtered
	end)

	-- Chevron rotation
	local chevronRotation = spring(function()
		return if isOpen() then 0 else -90
	end, 0.2)

	local function scrollToSelected()
		local list = listRef()
		if not list then return end
		local opts = filteredOptions()
		if #opts == 0 then return end

		local selectedItem = list:FindFirstChild("Option_" .. selectedIndex())
		if selectedItem then
			local itemPos = selectedItem.AbsolutePosition.Y
			local listTop = list.AbsolutePosition.Y
			local listBottom = listTop + list.AbsoluteSize.Y

			if itemPos > listBottom then
				list.CanvasPosition = Vector2.new(0, list.CanvasPosition.Y + (itemPos - listBottom) + 30)
			end
			if itemPos < listTop then
				list.CanvasPosition = Vector2.new(0, list.CanvasPosition.Y - (listTop - itemPos) - 10)
			end
		end
	end

	local function selectOption(option: string)
		isOpen(false)
		searchText("")
		local tb = textBoxRef()
		if tb then
			tb:ReleaseFocus(false)
		end
		props.onChange(option)
	end

	local function selectCurrentOption()
		local opts = filteredOptions()
		local idx = selectedIndex()
		if opts[idx] then
			selectOption(opts[idx])
		end
	end

	local function handleUpDown(direction: string)
		local opts = filteredOptions()
		if #opts == 0 then return end
		local idx = selectedIndex()
		if direction == "down" then
			selectedIndex(math.min(idx + 1, #opts))
		else
			selectedIndex(math.max(idx - 1, 1))
		end
		scrollToSelected()
	end

	local optionItems = indexes(filteredOptions, function(optionValue: () -> string, index: number)
		local itemHovered = source(false)

		local isSelected = derive(function()
			return selectedIndex() == index
		end)

		local button = create "TextButton" {
			Name = "Option_" .. index,
			LayoutOrder = index,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = function()
				local c = theme.colors()
				if isSelected() then
					return c.accent
				end
				if itemHovered() then
					return c.backgroundTertiary
				end
				return if index % 2 == 0 then c.backgroundSecondary else c.background
			end,
			BorderSizePixel = 0,
			Text = optionValue,
			TextSize = theme.fontSize.normal,
			FontFace = theme.fontMedium,
			TextColor3 = function()
				local c = theme.colors()
				return if isSelected() then Color3.new(1, 1, 1) else c.foreground
			end,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
			ZIndex = 10,

			Activated = function()
				selectOption(optionValue())
			end,

			MouseEnter = function()
				itemHovered(true)
			end,

			MouseLeave = function()
				itemHovered(false)
			end,

			create "UIPadding" {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			},
		}

		return button
	end)

	return create "Frame" {
		Name = "Dropdown_" .. props.label,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = visible,
		ClipsDescendants = false,

		create "UIListLayout" {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		},

		-- Label
		create "TextLabel" {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = props.label,
			TextColor3 = function()
				return theme.colors().foregroundMuted
			end,
			TextSize = theme.fontSize.small,
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = theme.fontMedium,
		},

		-- Trigger button
		create "Frame" {
			Name = "Trigger",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = function()
				local c = theme.colors()
				if isOpen() then
					return c.backgroundTertiary
				end
				if isHovered() then
					return c.backgroundTertiary
				end
				return c.backgroundSecondary
			end,
			BorderSizePixel = 0,

			create "UICorner" {
				CornerRadius = UDim.new(0, theme.radius.sm),
			},

			create "UIStroke" {
				Color = function()
					local c = theme.colors()
					return if isOpen() then c.accent else c.border
				end,
				Thickness = 1,
				Transparency = function()
					return if isOpen() then 0 else 0.25
				end,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			},

			-- Display text (shown when not searching)
			create "TextButton" {
				Name = "SelectButton",
				Size = UDim2.new(1, -30, 1, 0),
				Position = UDim2.fromOffset(10, 0),
				BackgroundTransparency = 1,
				Text = function()
					return props.value() or "Select..."
				end,
				TextColor3 = function()
					local c = theme.colors()
					return if props.value() then c.foreground else c.foregroundMuted
				end,
				TextSize = theme.fontSize.normal,
				FontFace = theme.font,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
				Visible = function()
					return not isOpen()
				end,
				ZIndex = 4,

				Activated = function()
					isOpen(true)
					searchText("")
					selectedIndex(1)
					local tb = textBoxRef()
					if tb then
						tb.Text = ""
						tb:CaptureFocus()
					end
				end,
			},

			-- Search TextBox (shown when open)
			create "TextBox" {
				Name = "SearchBox",
				Size = UDim2.new(1, -30, 1, 0),
				Position = UDim2.fromOffset(10, 0),
				BackgroundTransparency = 1,
				Text = "",
				PlaceholderText = "Type to search...",
				PlaceholderColor3 = function()
					return theme.colors().foregroundMuted
				end,
				TextColor3 = function()
					return theme.colors().foreground
				end,
				TextSize = theme.fontSize.normal,
				FontFace = theme.font,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				Visible = isOpen,
				ZIndex = 6,

				function(tb: TextBox)
					textBoxRef(tb)
				end,

				Vide.changed("Text", function(text: string)
					searchText(text)
					selectedIndex(1)

					local lowerText = string.lower(text)
					if lowerText ~= "" then
						local opts = filteredOptions()
						for i, opt in opts do
							if string.lower(opt) == lowerText then
								selectedIndex(i)
								break
							end
						end
					end
				end),

				InputBegan = function(input: InputObject)
					local key = input.KeyCode
					if key == Enum.KeyCode.Down then
						handleUpDown("down")
					elseif key == Enum.KeyCode.Up then
						handleUpDown("up")
					elseif key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter then
						if isOpen() and #filteredOptions() > 0 then
							selectCurrentOption()
						end
					elseif key == Enum.KeyCode.Escape then
						isOpen(false)
						searchText("")
						local tb = textBoxRef()
						if tb then
							tb:ReleaseFocus(false)
						end
					end
				end,

				FocusLost = function(enterPressed: boolean)
					if enterPressed then
						if isOpen() and #filteredOptions() > 0 then
							selectCurrentOption()
						end
					else
						task.delay(0.1, function()
							if isOpen() then
								isOpen(false)
								searchText("")
							end
						end)
					end
				end,
			},

			-- Chevron indicator
			create "TextLabel" {
				Name = "Chevron",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundTransparency = 1,
				Text = "\226\150\188",
				TextColor3 = function()
					return theme.colors().foregroundMuted
				end,
				TextSize = 12,
				Rotation = chevronRotation,
				ZIndex = 3,
			},

			MouseEnter = function()
				isHovered(true)
			end,

			MouseLeave = function()
				isHovered(false)
			end,
		},

		-- Option list
		create "ScrollingFrame" {
			Name = "OptionList",
			LayoutOrder = 3,
			Size = function()
				local opts = filteredOptions()
				local itemHeight = 26
				local maxHeight = 200
				local totalHeight = #opts * itemHeight
				return UDim2.new(1, 0, 0, math.min(totalHeight, maxHeight))
			end,
			BackgroundColor3 = function()
				return theme.colors().background
			end,
			BorderSizePixel = 0,
			ScrollBarThickness = 6,
			ScrollBarImageColor3 = function()
				return theme.colors().scrollbar
			end,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = isOpen,
			ZIndex = 5,
			ClipsDescendants = true,

			function(sf: ScrollingFrame)
				listRef(sf)
			end,

			create "UICorner" {
				CornerRadius = UDim.new(0, theme.radius.sm),
			},

			create "UIStroke" {
				Color = function()
					return theme.colors().border
				end,
				Thickness = 1,
				Transparency = 0.2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			},

			create "UIListLayout" {
				SortOrder = Enum.SortOrder.LayoutOrder,
			},

			create "UIPadding" {
				PaddingTop = UDim.new(0, 2),
				PaddingBottom = UDim.new(0, 2),
			},

			optionItems,
		},
	}
end

return Dropdown
