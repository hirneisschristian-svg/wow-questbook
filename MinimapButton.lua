local button = CreateFrame("Button", "QuestbookMinimapButton", Minimap)
button:SetFrameStrata("MEDIUM")
button:SetSize(24, 24)
button:SetMovable(true)
button:RegisterForDrag("LeftButton")
button:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMLEFT", -10, -10)

button:SetNormalTexture("Interface\\GossipFrame\\ActiveQuestIcon")

button:SetScript("OnDragStart", function(self)
    self:StartMoving()
end)

button:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
end)

button:SetScript("OnMouseUp", function(self, button)
    if button == "LeftButton" then
        Questbook:ToggleWindow()
    end
end)

button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("Questbook", 1,1,1)
    GameTooltip:AddLine("Left-Click: Open Quest Window", 0.8,0.8,0.8)
    GameTooltip:Show()
end)

button:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)
