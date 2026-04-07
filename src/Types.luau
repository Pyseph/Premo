--!strict
--[[
	Premo Types
	Shared type definitions for the UI library
]]

-- Theme
export type ThemePreset = "Studio" | "Light" | "Dark"

export type ThemeColors = {
	background: Color3,
	backgroundSecondary: Color3,
	backgroundTertiary: Color3,
	foreground: Color3,
	foregroundSecondary: Color3,
	foregroundMuted: Color3,
	accent: Color3,
	accentHover: Color3,
	accentPressed: Color3,
	border: Color3,
	borderHover: Color3,
	success: Color3,
	error: Color3,
	warning: Color3,
	info: Color3,
	scrollbar: Color3,
	scrollbarHover: Color3,
}

-- Toast notifications
export type ToastType = "success" | "error" | "warning" | "info"

export type Toast = {
	id: string,
	type: ToastType,
	message: string,
	duration: number?,
}

return nil
