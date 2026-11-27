local addonName, PT = ...
_G["PlainsTrain"] = PT

PT.MAX_PCT_INCREASE =	60
PT.PCT_PER_STACK	=	2
PT.MAX_STACKS		=	PT.MAX_PCT_INCREASE / PT.PCT_PER_STACK
PT.BUFF_SPELL_ID    =	1299038
PT.PASSIVE_SPELL_ID =	1259918

PT.currentStacks = 0
PT.emotePerformed = false

local PLAINSTRANSETTINGS = {
	enabled = true
}

function PrintMessage(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100PlainsTrain:|r " .. tostring(msg))
end

function InitDb()
	PlainsTrainSettings = PlainsTrainSettings or {}
	for k, v in pairs(PLAINSTRANSETTINGS) do
		PlainsTrainSettings[k] = PlainsTrainSettings[k] or v
	end
end

function Update()
	if C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
        local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, PT.BUFF_SPELL_ID)
        if ok and aura then
            PT.currentStacks = aura.applications
        end
    end
end

function Emote()
	if PT.currentStacks >= PT.MAX_STACKS and
		(not PT.emotePerformed) and
		PlainsTrainSettings.enabled then
		if C_ChatInfo and C_ChatInfo.PerformEmote then
			C_ChatInfo.PerformEmote("train")
			PT.emotePerformed = true
			PrintMessage("CHUGGA CHUGGA")
		end
	end
end

function Reset()
	if PT.emotePerformed and PT.currentStacks ~= PT.MAX_STACKS then
		PT.emotePerformed = false
	end
end

SLASH_PLAINTRAIN1 = "/plaintrain"
SlashCmdList.PLAINTRAIN = function(msg, editBox)
	PlainsTrainSettings.enabled = not PlainsTrainSettings.enabled
	PT.emotePerformed = false
	PrintMessage("PlainsTrain is now " .. (PlainsTrainSettings.enabled and "enabled" or "disabled"))
end

local eventFrame = CreateFrame("Frame", "PlanTrainEventFrame")
eventFrame:RegisterEvent("UNIT_AURA")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(self, event, ...)
	if event == "ADDON_LOADED" then
		InitDb()
	end
	if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
		PrintMessage("PlainsTrain loaded. PlainsTrain is currently " .. (PlainsTrainSettings.enabled and "enabled" or "disabled") )
	end
    if event == "UNIT_AURA" then
	   local unit = ...
	   if unit == "player" then
		   Update()
		   Emote()
		   Reset()
	   end
   end
end)
