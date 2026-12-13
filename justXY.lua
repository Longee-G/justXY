local XYFrame = CreateFrame("Frame", nil, Minimap, "BackdropTemplate")
XYFrame:SetPoint("BOTTOM", Minimap, 0, -25)
-- XYFrame:SetPoint("TOPLEFT", Minimap, 0, 25)
XYFrame:SetSize(90, 20)
XYFrame:SetBackdrop(BACKDROP_TUTORIAL_16_16)

XYFrame:CreateFontString("XYText", "OVERLAY", "NumberFontNormalSmall")
XYText:SetPoint("CENTER")
XYText:SetTextColor(1, 1, 1, 1)
XYText:SetFont(STANDARD_TEXT_FONT, 14, "THINOUTLINE")

local interval = 0
XYFrame:SetScript("OnUpdate", function(self, elapsed) 
  interval = interval + elapsed
  if(interval < 0.1) then return else interval = 0 end
  local map = C_Map.GetBestMapForUnit("player")
  if not map then 
    -- XYText:SetText("no map") 
    return 
  end
  local pos = C_Map.GetPlayerMapPosition(map, "player")
  if not pos then 
    -- XYText:SetText("--,--") 
  return end
  -- XYText:SetText(string.format("%.2f, %.2f", pos.x*100, pos.y*100))
end)

XYFrame:SetScript("OnEnter", function(self, motion) 
  GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
  GameTooltip:AddLine("Player Coordinates Tracker")
  GameTooltip:AddLine("|cFF00FF00/xy X Y|r to set waypoint", 1, 1, 1)
  GameTooltip:Show()
end)
XYFrame:SetScript("OnLeave", function(self, motion)
  GameTooltip:Hide()
end)

-- register slash for justXY
SLASH_COORD1 = "/coord"
SLASH_COORD2 = "/wp"
SLASH_COORD3 = "/xy"
SLASH_COORD4 = "/way"
SlashCmdList.COORD = function(msg, editBox)
  --print("msg="..msg)
  local x, y = msg:match("^%s*(%d+%.?%d*)%s+(%d+%.?%d*)%s*$")
  if not x or not y then 
    print("<justXY>|cFFFF0000Invalid format! Usage: /xy X Y|r")
    print("<justXY>|cFF00FF00Example: /xy 56.7 32.1|r")
    return 
  end
  x = tonumber(x)
  y = tonumber(y)
  if not x or not y then print("<justXY> Invalid coordinates. Numbers required.") return end
  x = math.min(100, math.max(0, x))
  y = math.min(100, math.max(0, y))
  --print("x="..x..",y="..y)
  local map = C_Map.GetBestMapForUnit("player")
  if map and C_Map.CanSetUserWaypointOnMap(map) then
    --local pos = C_Map.GetPlayerMapPosition(map, "player")
    PlaySound(SOUNDKIT.UI_MAP_WAYPOINT_CLICK_TO_PLACE);
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(map, x/100, y/100))
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
  end
end

-- 测试代码
-- 1. 定义菜单生成函数（核心逻辑）
-- 这个函数会在每次菜单弹出时被调用，用来构建菜单内容
local function MyMenuGenerator(owner, rootDescription)
  rootDescription:CreateTitle("小地图快捷菜单")
  
  -- 菜单项 A：执行自定义功能
  rootDescription:CreateButton("德拉诺之王：要塞", function()
      ShowGarrisonLandingPage(2)
  end)
  
  -- 菜单项 B：执行另一个自定义功能
  rootDescription:CreateButton("军团再临：职业大厅", function()
    ShowGarrisonLandingPage(3)
  end)
  
  -- 菜单项 C：执行第三个自定义功能
  rootDescription:CreateButton("争霸艾泽拉斯：战争战役报告", function()
    ShowGarrisonLandingPage(9)
  end)

  rootDescription:CreateButton("暗影国度：指挥台", function()
    ShowGarrisonLandingPage(111)
  end)

  rootDescription:CreateDivider()
--[[
  /console scriptErrors 1
  SetCVar("scriptErrors", 1)
  GetCVar("scriptErrors")
--]]
  rootDescription:CreateCheckbox("Lua错误开启", 
    function() return (GetCVar("scriptErrors")=="1") and true or false end, 
    function()
      if GetCVar("scriptErrors")=="1" then
        SetCVar("scriptErrors", 0)
        --print("scriptErrors:0")
      else
        SetCVar("scriptErrors", 1)
        --print("scriptErrors:1")
      end
    end)
  end



local btn = CreateFrame("Button", "ExMinimapPopupBtn", Minimap)

-- btn:SetNormalTexture("Interface\\Icons\\INV_Misc_QuestionMark")
-- use atlas texture
btn:SetNormalAtlas("groupfinder-eye-single")

btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
--[[
local icon = btn:CreateTexture(nil, "ARTWORK")
icon:SetAllPoints(btn)
icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark") 
icon:SetMask("Textures\\MinimapMask") 

local alterBG = btn:CreateTexture(nil, "BORDER")
alterBG:SetAtlas("GarrLanding-MinimapAlertBG", true)
alterBG:SetAlpha(0)
alterBG:Hide()
--]]


btn:SetSize(40, 40)

-- 
local function SetButtonPosition(button, radius, angle)
  local x = math.cos(angle) * radius
  local y = math.sin(angle) * radius
  button:SetPoint("CENTER", Minimap, "CENTER", x, y)
  button:SetFrameStrata("HIGH")
  button:SetFrameLevel(Minimap:GetFrameLevel() + 10)
end

-- btn:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 0, 0)
SetButtonPosition(btn, Minimap:GetWidth()/2, math.pi * 0.75)




-- bind click event
btn:SetScript("OnClick", function(self)
  --print("btn:click")
  -- CreateContextMenu 会在光标位置生成菜单
  MenuUtil.CreateContextMenu(self, MyMenuGenerator)
end)

-- add mouse hover info
btn:SetScript("OnEnter", function(self, motion)
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:SetText("我的弹出菜单")
  GameTooltip:Show()
end)

btn:SetScript("OnLeave", function(self, motion)
  GameTooltip:Hide()
end)