local LA = LootAnchor

-- DB_VERSION goes up when settings are renamed or removed; the steps run once.
local DB_VERSION = 2

local function Migrate(db)
  if (db.DbVersion or 0) >= DB_VERSION then return end
  db.DbVersion = DB_VERSION
end

LA.On("ADDON_LOADED", function(addonName)
  if addonName ~= LA.AddonName then return end
  LootAnchorDB = LootAnchorDB or {}
  LA.db = LootAnchorDB -- alias of LA.GetOptions(), kept for existing callers
  Migrate(LA.db)
  if LA.BuildSettingsPage then LA.BuildSettingsPage() end
end)
