--!strict
--[[
	Premo — A Vide-based UI component library for Roblox Studio plugins
	Name origin: Pro + Emo → Premo
]]

local Theme = require(script.Theme)
local Types = require(script.Types)

-- Components
local Button = require(script.components.Button)
local TextInput = require(script.components.TextInput)
local Select = require(script.components.Select)
local Dropdown = require(script.components.Dropdown)
local Modal = require(script.components.Modal)
local Toast = require(script.components.Toast)
local Tooltip = require(script.components.Tooltip)
local Tabs = require(script.components.Tabs)
local SegmentedTabs = require(script.components.SegmentedTabs)
local Loading = require(script.components.Loading)
local EmptyState = require(script.components.EmptyState)
local VirtualizedList = require(script.components.VirtualizedList)

export type Theme = Theme.Theme
export type ThemePreset = Types.ThemePreset
export type ThemeColors = Types.ThemeColors
export type Toast = Types.Toast
export type ToastType = Types.ToastType

return {
	-- Theme
	Theme = Theme,

	-- Components
	Button = Button,
	TextInput = TextInput,
	Select = Select,
	Dropdown = Dropdown,
	Modal = Modal,
	Toast = Toast,
	Tooltip = Tooltip,
	Tabs = Tabs,
	SegmentedTabs = SegmentedTabs,
	Loading = Loading,
	EmptyState = EmptyState,
	VirtualizedList = VirtualizedList,
}
