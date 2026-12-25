-- BumperTap: with Steam Input sending a key on a bumper tap (bound to targeting in WoW) and the
-- bumper itself on a hold, a tap acts as the bumper while a window or menu has bound the bumpers
-- (tabs, pages ...), and targets otherwise.
--
-- The tap keys are found by themselves: every key (not a controller button) bound to targeting.
-- "Previous" targeting goes with the left bumper, "nearest"/"next" with the right; the scroll wheel
-- always goes wheel up = left, wheel down = right.
--
-- How: while the Gamepad UI has more than its core bindings up (a window's), the bumpers' current
-- binding is copied onto those keys (an override, ours). Only bindings are read and set: none of
-- Blizzard's code is run or written, so the Gamepad UI stays untainted. Bindings can't change in
-- combat: then it catches up after combat.

local LEFT, RIGHT = "PADLSHOULDER", "PADRSHOULDER"
local ACTIONS = {
	TARGETPREVIOUSENEMY = LEFT, TARGETPREVIOUSENEMYPLAYER = LEFT, TARGETPREVIOUSFRIEND = LEFT,
	TARGETPREVIOUSFRIENDPLAYER = LEFT, TARGETPREVIOUSANY = LEFT,
	TARGETNEARESTENEMY = RIGHT, TARGETNEARESTENEMYPLAYER = RIGHT, TARGETNEARESTFRIEND = RIGHT,
	TARGETNEARESTFRIENDPLAYER = RIGHT, TARGETNEARESTANY = RIGHT,
}
local WHEEL = { MOUSEWHEELUP = LEFT, MOUSEWHEELDOWN = RIGHT }

local owner = CreateFrame("Frame")
local taps = {}          -- key -> the bumper it stands for (found from your bindings)
local current = {}       -- key -> the action copied onto it (none: the key's own binding)
local enabled = true
local debug = false      -- (true: a chat line on each switch)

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

-- the tap keys: read while none of ours is set, so they're your own bindings
local function FindTaps()
	local found = {}
	for action, bumper in pairs(ACTIONS) do
		local keys = { GetBindingKey(action) }
		for _, key in ipairs(keys) do
			if type(key) == "string" and not key:find("PAD", 1, true) then
				local base = key:match("([^%-]+)$")      -- (the wheel with a modifier is still the wheel)
				found[key] = WHEEL[base] or bumper
			end
		end
	end
	taps = found
end

local function Same(a, b)
	for k, v in pairs(a) do if b[k] ~= v then return false end end
	for k, v in pairs(b) do if a[k] ~= v then return false end end
	return true
end

local function Say(menu)
	if not debug then return end
	local parts = {}
	for key, action in pairs(current) do parts[#parts + 1] = key .. " = " .. action end
	print("|cffe6b85cBumperTap|r menu " .. tostring(menu) .. ": " .. (#parts > 0 and table.concat(parts, ", ") or "nothing copied"))
end

-- Some addon windows read the controller's bumpers themselves (not through bindings), so there is
-- no binding to copy. While one is open, a tap clicks a button of ours that hands it the bumper
-- press as the controller would:
--   Forever Dungeon Journal: its GamePadPress (turns its tabs)
--   Controller Companion's wheel: its frame's own controller press and release scripts (pages)
local PAD_FRAMES = { "ControllerCompanionWheel", "ControllerCompanionAuctionWindow" }

local function PadTarget()
	local f = _G.ForeverDungeonJournalFrame
	local ns = _G.ForeverDungeonJournal_NS
	if f and f:IsShown() and type(ns) == "table" and type(ns.GamePadPress) == "function" then
		return function(bumper) ns.GamePadPress(bumper) end
	end
	for _, name in ipairs(PAD_FRAMES) do
		local frame = _G[name]
		if type(frame) == "table" and frame.IsVisible and frame:IsVisible() and frame:GetScript("OnGamePadButtonDown") then
			return function(bumper)
				frame:GetScript("OnGamePadButtonDown")(frame, bumper)
				local up = frame:GetScript("OnGamePadButtonUp")
				if up then up(frame, bumper) end
			end
		end
	end
end
local padAction = {}
for _, bumper in ipairs({ LEFT, RIGHT }) do
	local name = "BumperTapPad" .. (bumper == LEFT and "Left" or "Right")
	local b = CreateFrame("Button", name, UIParent)
	b:RegisterForClicks("AnyDown")
	b:SetScript("OnClick", function()
		local press = PadTarget()
		if press then pcall(press, bumper) end
	end)
	padAction[bumper] = "CLICK " .. name .. ":LeftButton"
end

local function Sync()
	if InCombatLockdown() then return end
	local pad = enabled and PadTarget() ~= nil
	local menu = enabled and (pad or MenuUp())
	if not menu then
		if next(current) then
			ClearOverrideBindings(owner)
			current = {}
			Say(menu)
		end
		FindTaps()
		return
	end
	local want = {}
	for key, bumper in pairs(taps) do
		local action = pad and padAction[bumper] or GetBindingAction(bumper, true)
		if action and action ~= "" then want[key] = action end
	end
	if Same(want, current) then return end
	ClearOverrideBindings(owner)
	for key, action in pairs(want) do
		SetOverrideBinding(owner, true, key, action)
	end
	current = want
	Say(menu)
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
	elseif msg == "debug" then
		debug = not debug
	end
	local list = {}
	for key, bumper in pairs(taps) do list[#list + 1] = key .. " (" .. (bumper == LEFT and "left" or "right") .. ")" end
	table.sort(list)
	print(("|cffe6b85cBumperTap|r %s. Tap keys found: %s. Menu up: %s."):format(enabled and "on" or "off",
		#list > 0 and table.concat(list, ", ") or "none (bind a key to targeting)", tostring(MenuUp())))
end
