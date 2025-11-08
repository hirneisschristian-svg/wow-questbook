-- Erstellen des Rahmens für die Questbuch-Oberfläche
local frame = CreateFrame("Frame", "QuestbookWindow", UIParent, "BasicFrameTemplateWithInset")
frame:SetSize(500, 600)
frame:SetPoint("CENTER")
frame:Hide()

frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
frame.title:SetPoint("TOP", 0, -10)
frame.title:SetText("Questbook")

-- Steuerleiste für die Quests
local controlBar = CreateFrame("Frame", nil, frame)
controlBar:SetPoint("TOPLEFT", 10, -28)
controlBar:SetSize(480, 24)

local function CreateSmallButton(name, parent, label)
    local btn = CreateFrame("Button", name, parent, "UIPanelButtonTemplate")
    btn:SetText(label)
    btn:SetSize(70, 20)
    return btn
end

controlBar.allBtn        = CreateSmallButton("QB_AllBtn",        controlBar, "All")
controlBar.completedBtn  = CreateSmallButton("QB_CompletedBtn",  controlBar, "Completed")
controlBar.incompleteBtn = CreateSmallButton("QB_IncompleteBtn", controlBar, "Incomplete")
controlBar.sortBtn       = CreateSmallButton("QB_SortBtn",       controlBar, "Sort")
controlBar.zoneBtn       = CreateSmallButton("QB_ZoneBtn",       controlBar, "Zone ▼")

controlBar.allBtn:SetPoint("LEFT", controlBar, "LEFT", 0, 0)
controlBar.completedBtn:SetPoint("LEFT", controlBar.allBtn, "RIGHT", 4, 0)
controlBar.incompleteBtn:SetPoint("LEFT", controlBar.completedBtn, "RIGHT", 4, 0)
controlBar.sortBtn:SetPoint("LEFT", controlBar.incompleteBtn, "RIGHT", 12, 0)
controlBar.zoneBtn:SetPoint("LEFT", controlBar.sortBtn, "RIGHT", 12, 0)

-- Modus Setup
local MODE_ALL        = "ALL"
local MODE_COMPLETED  = "COMPLETED"
local MODE_INCOMPLETE = "INCOMPLETE"

local state = { mode = MODE_ALL }

local function UpdateMode(newMode)
    state.mode = newMode
    -- Quests neu rendern, nachdem der Modus geändert wurde
    if frame:IsShown() then
        frame:Hide()
        frame:Show()
    end
end

controlBar.allBtn:SetScript("OnClick", function() UpdateMode(MODE_ALL)        end)
controlBar.completedBtn:SetScript("OnClick", function() UpdateMode(MODE_COMPLETED)  end)
controlBar.incompleteBtn:SetScript("OnClick", function() UpdateMode(MODE_INCOMPLETE) end)

-- Wrapper für das Überprüfen des Abschlussstatus einer Quest
local function IsCompleted(id)
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        return C_QuestLog.IsQuestFlaggedCompleted(id)  -- Verwendung der Classic API
    elseif IsQuestFlaggedCompleted then
        return IsQuestFlaggedCompleted(id)  -- Falls die API in älteren Versionen verwendet wird
    end
    return false  -- Standardmäßig als nicht abgeschlossen zurückgeben
end

-- Scroll Frame für Quests
local scrollFrame = CreateFrame("ScrollFrame", "QuestbookScrollFrame", frame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 10, -60)  
scrollFrame:SetPoint("BOTTOMRIGHT", -30, 10)

local content = CreateFrame("Frame", nil, scrollFrame)
content:SetSize(480, 400)  -- Setze die Größe der Scroll-Container
scrollFrame:SetScrollChild(content)

local fontHeight = 14
local rows = {}

-- Quests rendern
local function RenderQuestList()
    -- Überprüfen, ob die Quest-Datenbank existiert
    if not QuestDB or #QuestDB == 0 then
        return -- Wenn keine Quests vorhanden sind, nichts rendern
    end

    -- Vorherige Zeilen verstecken
    for i = 1, #rows do
        rows[i]:Hide()
    end

    local playerFaction = UnitFactionGroup("player")
    local filtered = {}

    -- Quests filtern und nach Modus und Fraktion anzeigen
    for _, data in ipairs(QuestDB) do
        if data.faction == playerFaction then
            local completed = IsCompleted(data.id)
            -- Quests nach Modus (ALL, COMPLETED, INCOMPLETE) filtern
            if state.mode == MODE_ALL or 
               (state.mode == MODE_COMPLETED and completed) or 
               (state.mode == MODE_INCOMPLETE and not completed) then
                table.insert(filtered, data)
            end
        end
    end

    -- Sortiere Quests nach Zone und Name
    table.sort(filtered, function(a, b)
        if a.zone == b.zone then
            return a.name < b.name
        else
            return a.zone < b.zone
        end
    end)

    -- Quests rendern
    local y = -2
    for i, data in ipairs(filtered) do
        local row = rows[i]
        if not row then
            row = CreateFrame("Frame", nil, content)
            row:SetSize(450, fontHeight)
            rows[i] = row
            row.nameFS = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.zoneFS = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.nameFS:SetPoint("LEFT", row, "LEFT", 0, 0)
            row.zoneFS:SetPoint("RIGHT", row, "RIGHT", 0, 0)
        end

        row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)

        local completed = IsCompleted(data.id)
        if completed then
            -- Abgeschlossene Quests grün färben
            row.nameFS:SetText("|cff00ff00" .. data.name .. "|r")
        else
            -- Nicht abgeschlossene Quests rot färben
            row.nameFS:SetText("|cffff5555" .. data.name .. "|r")
        end
        row.zoneFS:SetText(data.zone)
        row:Show()

        y = y - fontHeight - 2
    end

    -- Höhe des Inhalts anpassen
    content:SetHeight(math.abs(y))
end

frame:SetScript("OnShow", RenderQuestList)

-- Initiales Rendern der Quests
RenderQuestList()
