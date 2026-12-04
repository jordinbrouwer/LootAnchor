std = "lua51"
max_line_length = false
exclude_files = { ".git/**" }

globals = { "LootAnchor", "LootAnchorDB", "SLASH_LOOTANCHOR1", "SLASH_LOOTANCHOR2", "SlashCmdList" }

read_globals = {
  "CreateFrame", "UIParent", "GroupLootContainer", "AlertFrame", "hooksecurefunc", "wipe", "GetCursorPosition",
  "C_Timer", "UIParent_ManageFramePositions", "AlertFrame_FixAnchors", "GroupLootContainer_Update", "Settings",
  "SettingsPanel", "HideUIPanel", "InCombatLockdown", "IsMouseButtonDown", "GetLocale", "PixelUtil",
}
