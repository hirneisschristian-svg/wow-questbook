local addonName = ...
Questbook = {}
Questbook.state = {
    mode = "ALL", -- ALL / COMPLETED / INCOMPLETE
    sort = "ZONE_NAME_ASC",
    zone = "ALL"
}

QuestbookHistory = QuestbookHistory or {}

-- Dedup Safety
local function QuestDB_Dedup()
    if not QuestDB then return end
    local seen = {}
    local clean = {}
    for _,q in ipairs(QuestDB) do
        if not seen[q.id] then
            table.insert(clean, q)
            seen[q.id] = true
        end
    end
    QuestDB = clean
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")

f:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        
        if not QuestbookHistory then
            QuestbookHistory = {}
        end

        -- ensure DB is deduped once on load
        QuestDB_Dedup()

        print("|cffFFD700Questbook loaded.|r Type /questbook")

        SLASH_QUESTBOOK1 = "/questbook"
        SlashCmdList["QUESTBOOK"] = function()
            Questbook:ToggleWindow()
        end
    end
end)

function Questbook:ToggleWindow()
    if QuestbookWindow:IsShown() then
        QuestbookWindow:Hide()
    else
        QuestbookWindow:Show()
    end
end
