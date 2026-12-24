-- BumperTap: with Steam Input sending the mouse wheel on a bumper tap (left bumper = wheel up,
-- right bumper = wheel down) and the bumper itself on a hold, a tap acts as the bumper while a
-- window or menu has bound the bumpers (tabs, pages ...), and as your wheel binding (targeting) otherwise.
--
-- How: while the Gamepad UI has more than its core bindings up (a window's), the bumpers' current
-- binding is copied onto the wheel (an override, ours). Only bindings are read and set: none of
-- Blizzard's code is run or written, so the Gamepad UI stays untainted. Bindings can't change in
-- combat: then it catches up after combat.

local PAIRS = {
	{ wheel = "MOUSEWHEELUP", bumper = "PADLSHOULDER" },
	{ wheel = "MOUSEWHEELDOWN", bumper = "PADRSHOULDER" },
}

local owner = CreateFrame("Frame")
local current = {}       -- wheel -> the action copied onto it (nil: none, the wheel's own binding)
local enabled = true
local debug = false         -- (true: a chat line on each switch)

local function Manager()
	local util = _G.GamepadSharedUtility
	return util and (util.InputBindingManager or (util.BindingStack and util.BindingStack.InputBindingManager))
end

local function MenuUp()
	if not (InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()) then return false end
	local mgr = Manager()
	if type(mgr) ~= "table" then return false end
	-- (read only: whether only the world's bindings are up; the method first, then the field it keeps)
	local core
	if type(mgr.IsOnlyCoreBindingSetActive) == "function" then
		local ok, v = pcall(mgr.IsOnlyCoreBindingSetActive, mgr)
		if ok then core = v end
	end
	if core == nil then core = mgr.currentCoreBindingActive end
	if core == nil then return false end
	return not core
end

local function Sync()
	if InCombatLockdown() then return end
	local menu = enabled and MenuUp()
	local want = {}
	if menu then
		for _, p in ipairs(PAIRS) do
			local action = GetBindingAction(p.bumper, true)
			if action and action ~= "" then want[p.wheel] = action end
		end
	end
	local changed = false
	for _, p in ipairs(PAIRS) do
		if want[p.wheel] ~= current[p.wheel] then changed = true end
	end
	if not changed then return end
	ClearOverrideBindings(owner)
	for wheel, action in pairs(want) do
		SetOverrideBinding(owner, true, wheel, action)
	end
	current = want
	if debug then
		print(("|cffe6b85cBumperTap|r menu %s: wheel up %s, wheel down %s"):format(tostring(menu),
			tostring(want.MOUSEWHEELUP), tostring(want.MOUSEWHEELDOWN)))
	end
end

local wait = 0
owner:SetScript("OnUpdate", function(_, elapsed)
	wait = wait - elapsed
	if wait > 0 then return end
	wait = 0.05
	Sync()
end)
owner:RegisterEvent("PLAYER_REGEN_ENABLED")
owner:SetScript("OnEvent", Sync)

SLASH_BUMPERTAP1 = "/bumpertap"
SlashCmdList.BUMPERTAP = function(msg)
	msg = (msg or ""):lower()
	if msg == "on" or msg == "off" then
		enabled = msg == "on"
		Sync()
	end
	local mgr = Manager()
	print("|cffe6b85cBumperTap|r manager " .. type(mgr) .. ", field " .. tostring(type(mgr) == "table" and mgr.currentCoreBindingActive)
		.. ", stack " .. tostring(type(mgr) == "table" and type(mgr.bindingSetStack) == "table" and #mgr.bindingSetStack)
		.. ", gamepad UI " .. tostring(InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled())
		.. ", bumpers " .. tostring(GetBindingAction("PADLSHOULDER", true)) .. " / " .. tostring(GetBindingAction("PADRSHOULDER", true)))
	print(("|cffe6b85cBumperTap|r %s. Menu bindings up: %s. Wheel up: %s, wheel down: %s."):format(
		enabled and "on" or "off", tostring(MenuUp()),
		tostring(current.MOUSEWHEELUP or GetBindingAction("MOUSEWHEELUP", true)),
		tostring(current.MOUSEWHEELDOWN or GetBindingAction("MOUSEWHEELDOWN", true))))
end
