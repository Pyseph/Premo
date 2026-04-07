--!strict
--[[
	SegmentedTabs Component
	Segmented control with sliding active indicator using Vide
	Originated from AV stage switcher plugin
]]

local Vide = require(script.Parent.Parent.Packages.Vide)
local Theme = require(script.Parent.Parent.Theme)

local create = Vide.create
local source = Vide.source
local derive = Vide.derive
local spring = Vide.spring

export type Tab = {
	id: string,
	label: string,
}

export type SegmentedTabsProps = {
	tabs: { Tab },
	activeTab: () -> string,
	onTabChange: (tabId: string) -> (),
}

local function SegmentedTabs(props: SegmentedTabsProps): Frame
	local theme = Theme.get()
	local tabCount = #props.tabs

	-- Find active tab index for sliding background position
	local activeIndex = derive(function(): number
		local active = props.activeTab()
		for i, tab in props.tabs do
			if tab.id == active then
				return i
			end
		end
		return 1
	end)

	-- Sliding background position (0-based fraction)
	local slideBgPos = spring(function()
		return (activeIndex() - 1) / tabCount
	end, 0.15, 0.8)

	-- Build tab buttons
	local tabButtons = {}
	for i, tab in props.tabs do
		local isHovered = source(false)

		local isActive = derive(function()
			return props.activeTab() == tab.id
		end)

		table.insert(tabButtons, create "TextButton" {
			Name = tab.id,
			LayoutOrder = i,
			Size = UDim2.new(1 / tabCount, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = tab.label,
			TextSize = theme.fontSize.normal,
			FontFace = function()
				return if isActive() then theme.fontMedium else theme.font
			end,
			TextColor3 = function()
				local c = theme.colors()
				if isActive() then
					return c.foreground
				end
				if isHovered() then
					return c.foreground
				end
				return c.foregroundMuted
			end,
			AutoButtonColor = false,
			ZIndex = 2,

			Activated = function()
				props.onTabChange(tab.id)
			end,

			MouseEnter = function()
				isHovered(true)
			end,

			MouseLeave = function()
				isHovered(false)
			end,
		})
	end

	return create "Frame" {
		Name = "SegmentedTabs",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = function()
			return theme.colors().background
		end,
		BorderSizePixel = 0,

		create "UIPadding" {
			PaddingLeft = UDim.new(0, theme.spacing.md),
			PaddingRight = UDim.new(0, theme.spacing.md),
			PaddingTop = UDim.new(0, theme.spacing.sm),
			PaddingBottom = UDim.new(0, theme.spacing.xs),
		},

		-- Segmented control background
		create "Frame" {
			Name = "ControlBg",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = function()
				return theme.colors().backgroundTertiary
			end,
			BorderSizePixel = 0,

			create "UICorner" {
				CornerRadius = UDim.new(0, theme.radius.sm),
			},

			create "UIStroke" {
				Color = function()
					return theme.colors().border
				end,
				Thickness = 1,
				Transparency = 0.35,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			},

			create "UIPadding" {
				PaddingLeft = UDim.new(0, 3),
				PaddingRight = UDim.new(0, 3),
				PaddingTop = UDim.new(0, 3),
				PaddingBottom = UDim.new(0, 3),
			},

			-- Sliding active indicator
			create "Frame" {
				Name = "SlideIndicator",
				Size = UDim2.new(1 / tabCount, -3, 1, 0),
				Position = function()
					return UDim2.new(slideBgPos(), 0, 0, 0)
				end,
				BackgroundColor3 = function()
					return theme.colors().accent
				end,
				BorderSizePixel = 0,
				ZIndex = 1,

				create "UICorner" {
					CornerRadius = UDim.new(0, 3),
				},
			},

			-- Tab buttons container
			create "Frame" {
				Name = "Buttons",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,

				create "UIListLayout" {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
				},

				unpack(tabButtons),
			},
		},
	}
end

return SegmentedTabs
