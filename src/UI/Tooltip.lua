local LA = LootAnchor
local UI = LA.UI
local THEME = UI.THEME

local Tip = {}
UI.Tip = Tip
do
  local MAX_W, PAD, PAD_TOP = 260, 10, 8
  local frame = CreateFrame("Frame", "LootAnchorTip", UIParent)
  frame:SetFrameStrata("TOOLTIP")
  frame:SetClampedToScreen(true)
  frame:Hide()
  UI.Fill(frame, unpack(THEME.TIP_BG))
  UI.AddBorder(frame, THEME.ACCENT)
  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -PAD_TOP)
  title:SetJustifyH("LEFT")
  title:SetTextColor(unpack(THEME.ACCENT))
  local body = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  body:SetJustifyH("LEFT")
  body:SetTextColor(1, 1, 1)
  body:SetSpacing(2)
  UI.ApplyOutline(frame)

  function Tip.Show(owner, anchor, titleText, ...)
    if not owner then return end
    local bodyText = table.concat({ ... }, "\n")
    local hasTitle = titleText ~= nil and titleText ~= ""
    local hasBody = bodyText ~= ""
    frame.owner = owner
    local width, height = 0, PAD_TOP + PAD
    title:SetShown(hasTitle)
    if hasTitle then
      title:SetWidth(0)
      title:SetText(titleText)
      width = title:GetStringWidth()
      height = height + title:GetStringHeight()
    end
    body:SetShown(hasBody)
    body:ClearAllPoints()
    if hasBody then
      body:SetWidth(0)
      body:SetText(bodyText)
      local bodyWidth = math.min(MAX_W, body:GetStringWidth())
      body:SetWidth(math.ceil(bodyWidth) + 1)
      width = math.max(width, bodyWidth)
      height = height + body:GetStringHeight() + (hasTitle and 4 or 0)
      if hasTitle then
        body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
      else
        body:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -PAD_TOP)
      end
    end
    frame:SetSize(math.ceil(width) + PAD * 2, math.ceil(height))
    frame:ClearAllPoints()
    if anchor == "LEFT" then
      frame:SetPoint("BOTTOMRIGHT", owner, "TOPLEFT", -2, 2)
    elseif anchor == "RIGHT" then
      frame:SetPoint("BOTTOMLEFT", owner, "TOPRIGHT", 2, 2)
    else
      frame:SetPoint("TOP", owner, "BOTTOM", 0, -4)
    end
    frame:Show()
  end

  function Tip.Hide(owner)
    if not owner or frame.owner == owner then
      frame:Hide()
      frame.owner = nil
    end
  end
end

function UI.AddTooltip(frame, text, title, owner, anchor)
  local function Resolve(value) if type(value) == "function" then return value() end return value end
  frame:HookScript("OnEnter", function(self)
    if self.clicked then return end
    UI.Tip.Show(owner or self, anchor or "BOTTOM", Resolve(title), Resolve(text))
  end)
  frame:HookScript("OnLeave", function(self) UI.Tip.Hide(owner or self) end)
end
