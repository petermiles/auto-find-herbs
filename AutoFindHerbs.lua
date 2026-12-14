-- Auto Find Herbs
-- Turns Find Herbs on when you log in / reload, and again after you come back from the dead
-- (dying drops tracking). It leaves you alone if you've picked a different tracking
-- (e.g. Find Minerals), unless you set "/autoherbs always".
--   /autoherbs          status
--   /autoherbs always   keep Find Herbs on even if you switch to something else
--   /autoherbs normal   only turn it on when no other tracking is on (default)
--   /autoherbs off|on   disable / enable the addon

local FIND_HERBS = 2383
AutoFindHerbsDB = AutoFindHerbsDB or {}
local P = "|cff33dd66Auto Find Herbs|r: "

local looting = false
local wanted = false        -- we have a pending "turn it on" request
local announced = false

-- Returns herbIndex, herbActive, otherSpellTrackingActive
local function scan()
  local herb, herbOn, otherOn
  local n = C_Minimap and C_Minimap.GetNumTrackingTypes and C_Minimap.GetNumTrackingTypes() or 0
  for i = 1, n do
    local ok, info = pcall(C_Minimap.GetTrackingInfo, i)
    if ok and type(info) == "table" then
      if info.spellID == FIND_HERBS then
        herb, herbOn = i, info.active and true or false
      elseif info.active and info.spellID and info.spellID ~= 0 then
        otherOn = true   -- Find Minerals, hunter tracks, etc.
      end
    end
  end
  return herb, herbOn, otherOn
end

local function canSwitch()
  if InCombatLockdown() or looting then return false end
  if UnitIsDeadOrGhost("player") or UnitOnTaxi("player") then return false end
  if UnitCastingInfo("player") or UnitChannelInfo("player") then return false end
  return true
end

-- Try to turn Find Herbs on. Returns true when done (on, or nothing to do).
local function try()
  if AutoFindHerbsDB.disabled then return true end
  local herb, herbOn, otherOn = scan()
  if not herb then return true end                       -- don't know Find Herbs
  if herbOn then return true end
  if otherOn and not AutoFindHerbsDB.always then return true end
  if not canSwitch() then return false end
  if pcall(C_Minimap.SetTracking, herb, true) then
    if not announced then print(P .. "Find Herbs turned on."); announced = true end
    return true
  end
  return false
end

-- Keep retrying every 2 seconds until it works (e.g. waiting for combat or a cast to end).
local ticker
local function request()
  wanted = true
  if ticker then return end
  ticker = C_Timer.NewTicker(2, function()
    if try() then wanted = false; ticker:Cancel(); ticker = nil end
  end)
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_UNGHOST", "PLAYER_ALIVE", "LOOT_OPENED", "LOOT_CLOSED",
  "MINIMAP_UPDATE_TRACKING", "PLAYER_REGEN_ENABLED" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, e, isLogin, isReload)
  if e == "LOOT_OPENED" then looting = true
  elseif e == "LOOT_CLOSED" then looting = false
  elseif e == "PLAYER_ENTERING_WORLD" then
    if isLogin or isReload then announced = false; C_Timer.After(3, request) end
  elseif e == "PLAYER_UNGHOST" or e == "PLAYER_ALIVE" then
    if not UnitIsDeadOrGhost("player") then C_Timer.After(1, request) end
  elseif e == "MINIMAP_UPDATE_TRACKING" then
    -- "always" mode: if something switched it off, put it back
    if AutoFindHerbsDB.always and not AutoFindHerbsDB.disabled then
      local _, herbOn = scan()
      if herbOn == false then request() end
    end
  end
end)

SLASH_AUTOFINDHERBS1 = "/autoherbs"
SlashCmdList.AUTOFINDHERBS = function(msg)
  msg = (msg or ""):lower():gsub("%s+", "")
  if msg == "always" then AutoFindHerbsDB.always = true; print(P .. "will keep Find Herbs on even if you switch tracking."); request()
  elseif msg == "normal" then AutoFindHerbsDB.always = nil; print(P .. "only turns Find Herbs on when no other tracking is on.")
  elseif msg == "off" then AutoFindHerbsDB.disabled = true; print(P .. "disabled.")
  elseif msg == "on" then AutoFindHerbsDB.disabled = nil; print(P .. "enabled."); request()
  else
    local herb, herbOn, otherOn = scan()
    print(P .. (AutoFindHerbsDB.disabled and "disabled" or "enabled") .. ", mode: " .. (AutoFindHerbsDB.always and "always" or "normal")
      .. ". Find Herbs is " .. (not herb and "not known" or herbOn and "ON" or "off")
      .. (otherOn and " (another tracking is on)" or "") .. ".")
    print(P .. "/autoherbs always | normal | on | off")
  end
end
