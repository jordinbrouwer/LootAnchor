local LA = LootAnchor
local UI = LA.UI
local THEME, LAYOUT = UI.THEME, UI.LAYOUT
local L = LA.Loc

local TEAL_CODE = "|cff1ad9ad"
local panel, tabs = nil, {}
local boxes = {}
local headerBar, fitHeader

local function BuildFrame()
  local frame = CreateFrame("Frame", "LootAnchorPanel", UIParent)
  frame:SetWidth(LAYOUT.PANEL_W)
  frame:SetFrameStrata("FULLSCREEN_DIALOG")
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:Hide()
  local saved = LA.db.toolbar
  if saved then
    frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", saved.x, saved.y)
  else
    frame:SetPoint("TOP", UIParent, "TOP", 0, -20)
  end
  UI.StyleWindow(frame)
  return frame
end

local function BuildHeader(frame)
  local bar = UI.CreateHeaderBand(frame, LAYOUT.HEADER - 3)
  bar:EnableMouse(true)
  bar:RegisterForDrag("LeftButton")
  bar:SetScript("OnDragStart", function() frame:StartMoving() end)
  bar:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    local x, y = frame:GetLeft(), frame:GetTop()
    if x then
      LA.db.toolbar = { x = x, y = y }
      frame:ClearAllPoints()
      frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
    end
  end)

  local logo = bar:CreateTexture(nil, "ARTWORK")
  logo:SetSize(34, 34)
  logo:SetPoint("LEFT", bar, "LEFT", 12, 0)
  logo:SetTexture(LA.Media.Logo)
  local title = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetTextColor(unpack(THEME.TITLE_TEXT))
  title:SetText(LA.AddonName)
  local subtitle = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
  subtitle:SetTextColor(unpack(THEME.SUBTITLE_TEXT))
  subtitle:SetWidth(LAYOUT.PANEL_W - 56 - 40)   -- stays clear of the close button
  subtitle:SetJustifyH("LEFT")
  subtitle:SetWordWrap(true)
  subtitle:SetText(L("header_sub"))
  local minH = LAYOUT.HEADER - 3
  function fitHeader()
    title:SetPoint("LEFT", bar, "LEFT", 56, (subtitle:GetStringHeight() + 2) / 2)
    local h = math.max(minH, math.ceil(title:GetStringHeight() + 2 + subtitle:GetStringHeight() + 14))
    if math.abs(bar:GetHeight() - h) < 0.5 then return false end
    bar:SetHeight(h)
    LAYOUT.HEADER = h + 3
    return true
  end
  fitHeader()
  headerBar = bar

  local close = UI.CreateCloseButton(bar, function() LA.ToggleOptions() end)
  close:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -9, 0)
end

local function BuildTabs(frame)
  local width = (LAYOUT.PANEL_W - LAYOUT.OUTER * 2 - 4) / 2
  tabs.edit = UI.FlatChip(frame, L("tab_edit"), width, LAYOUT.TAB_H, "flat", L("tip_edit"))
  tabs.edit:SetPoint("TOPLEFT", headerBar, "BOTTOMLEFT", LAYOUT.OUTER - 1, -LAYOUT.TOP)   -- the band is inset 1
  tabs.edit:SetScript("OnClick", function() LA.SetMode("edit") end)
  tabs.test = UI.FlatChip(frame, L("tab_test"), width, LAYOUT.TAB_H, "flat", L("tip_test"))
  tabs.test:SetPoint("LEFT", tabs.edit, "RIGHT", 4, 0)
  tabs.test:SetScript("OnClick", function() LA.SetMode("test") end)
end

local function BuildFooter(frame)
  local band = frame:CreateTexture(nil, "ARTWORK")
  band:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 1)
  band:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
  band:SetHeight(LAYOUT.FOOTER)
  band:SetColorTexture(unpack(THEME.HEADER))
  local line = frame:CreateTexture(nil, "ARTWORK")
  line:SetPoint("BOTTOMLEFT", band, "TOPLEFT", 0, 0)
  line:SetPoint("BOTTOMRIGHT", band, "TOPRIGHT", 0, 0)
  UI.OnePixel(line, true)
  line:SetColorTexture(THEME.BORDER[1], THEME.BORDER[2], THEME.BORDER[3], 1)
  local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  hint:SetPoint("LEFT", band, "LEFT", 10, 0)
  hint:SetTextColor(unpack(THEME.MUTED))
  hint:SetText(L("footer_hint", TEAL_CODE .. "/la|r"))
  local save = UI.FlatChip(frame, L("panel_save"), 68, 16, "primary", L("tip_save"))
  save:SetPoint("RIGHT", band, "RIGHT", -8, 0)
  save:SetScript("OnClick", function() LA.ToggleOptions() end)
end

local function BuildBoxes(frame)
  boxes.edit = UI.BuildEditBox(frame)
  boxes.test = UI.BuildTestBox(frame)
  for _, box in pairs(boxes) do
    local y = -(LAYOUT.TOP + LAYOUT.TAB_H + LAYOUT.TAB_GAP)
    box:SetPoint("TOPLEFT", headerBar, "BOTTOMLEFT", LAYOUT.OUTER - 1, y)
    box:SetPoint("TOPRIGHT", headerBar, "BOTTOMRIGHT", -(LAYOUT.OUTER - 1), y)
    box:Hide()
  end
end

local function SetPanelHeight()
  local box = LA.mode == "edit" and boxes.edit or boxes.test
  panel:SetHeight(LAYOUT.HEADER + LAYOUT.TOP + LAYOUT.TAB_H + LAYOUT.TAB_GAP + box:GetHeight() + LAYOUT.TAB_GAP + LAYOUT.FOOTER)
end

local function Build()
  panel = BuildFrame()
  BuildHeader(panel)
  BuildTabs(panel)
  BuildFooter(panel)
  BuildBoxes(panel)
  UI.ApplyOutline(panel)
  -- The first measure can come before WoW has the font; the description then gets one line too few.
  panel:HookScript("OnShow", function()
    C_Timer.After(0, function() if fitHeader() and LA.mode then SetPanelHeight() end end)
  end)
end

function UI.OverChrome()
  return (panel and panel:IsVisible() and panel:IsMouseOver()) or UI.OverPopup() or false
end

function LA.SetMode(mode)
  if not LA.open then return end
  local editing = mode == "edit"
  LA.mode = mode
  UI.SetEditing(editing)
  tabs.edit:SetSelected(editing)
  tabs.test:SetSelected(not editing)
  boxes.edit:SetShown(editing)
  boxes.test:SetShown(not editing)
  SetPanelHeight()
  if editing then
    LA.HideTests()
  else
    LA.Apply()
  end
end

function LA.ToggleOptions()
  if not LA.GetOptions() then return end
  if not panel then Build() end
  if LA.open then
    LA.SetMode("test")
    LA.open, LA.mode = false, nil
    LA.HideTests()
    panel:Hide()
    return
  end

  LA.snapshot = {}
  for _, t in ipairs(LA.targets) do
    local saved = LA.db[t.key]
    LA.snapshot[t.key] = { x = saved and saved.x, y = saved and saved.y, grow = LA.db[t.growKey] }
  end
  LA.open = true
  panel:Show()
  LA.SetMode("edit")
end
