-- Loaded by ~/.config/hypr/bindings.lua
-- In a terminal running tmux or nvim (title marked "[nav]"), SUPER + H/J/K/L is sent
-- as CTRL + ALT + H/J/K/L. They hand focus back to Hyprland when at their own edge
-- (see ~/.config/nvim/scripts/nav.sh).
local function forwards_navigation()
	local window = hl.get_active_window()
	if not window or not (window.title or ""):find("[nav]", 1, true) then
		return false
	end

	for _, tag in ipairs(window.tags or {}) do
		if tag:gsub("%*$", "") == "terminal" then
			return true
		end
	end

	return false
end

local function navigate(key, direction)
	return function()
		if not forwards_navigation() then
			hl.dispatch(hl.dsp.focus({ direction = direction }))
			return
		end

		-- Same down/up split as Omarchy's universal clipboard, to avoid stuck keys
		hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL ALT", key = key, state = "down" }))
		hl.timer(function()
			hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL ALT", key = key, state = "up" }))
		end, { timeout = 50, type = "oneshot" })
	end
end

o.bind("SUPER + H", "Focus on left window", navigate("H", "l"))
o.bind("SUPER + J", "Focus on below window", navigate("J", "d"))
o.bind("SUPER + K", "Focus on above window", navigate("K", "u"))
o.bind("SUPER + L", "Focus on right window", navigate("L", "r"))
