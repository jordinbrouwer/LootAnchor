LootAnchor = LootAnchor or {}
local LA = LootAnchor
LA.AddonName = ...

local MEDIA_DIR = "Interface\\AddOns\\" .. LA.AddonName .. "\\Media\\"
LA.Media = {
  Logo = MEDIA_DIR .. "Logo",
}

LA.GetOptions = function() return LootAnchorDB end

local handlers = {}
local eventFrame = CreateFrame("Frame")
eventFrame:SetScript("OnEvent", function(_, event, ...)
  for _, handler in ipairs(handlers[event]) do handler(...) end
end)

LA.On = function(event, handler)
  if not handlers[event] then
    handlers[event] = {}
    eventFrame:RegisterEvent(event)
  end
  table.insert(handlers[event], handler)
end
