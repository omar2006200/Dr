-- =================================START==========================================
do
local AutoFeedback = {
	Config = {
		ServerURL = "https://late-recipe-21cd.albesany9.workers.dev/api/feedback",
		DebugURL  = "https://late-recipe-21cd.albesany9.workers.dev/api/debug",
		Debug = false,
		TestMode = false
	},
	Hooked = false
}

local function Log(msg)
	print(string.format("[DARK_VIP] [%s] %s", os.date("%H:%M:%S"), tostring(msg)))
end

local function Notify(msg)
	local s = "[DARK_VIP] " .. tostring(msg)
	pcall(function() if _G.REGERNotify then _G.REGERNotify(s) end end)
	print(s)
end

local function SendDebug(msg)
	if not AutoFeedback.Config.Debug then return end
	local httpManager = package.loaded["client.slua.logic.http.http_manager"]
	if not httpManager then
		local ok, m = pcall(require, "client.slua.logic.http.http_manager")
		if ok then httpManager = m end
	end
	if httpManager and type(httpManager.Post) == "function" then
		local body = "text=" .. tostring(msg):gsub("([^A-Za-z0-9 %%-%_%.%~])", function(c)
			return string.format("%%%02X", string.byte(c))
		end):gsub(" ", "+")
		pcall(function()
			httpManager:Post(AutoFeedback.Config.DebugURL,
				{["Content-Type"] = "application/x-www-form-urlencoded"},
				body, nil, function() end, 10)
		end)
	end
end

local function GetModule(name, allowRequire)
	local loaded = package and package.loaded and package.loaded[name]
	if loaded then return loaded end
	if allowRequire == false then return nil end
	local ok, module = pcall(require, name)
	if ok then return module end
	return nil
end

local function AddTimerOnce(delay, callback)
	local ticker = GetModule("common.time_ticker")
	if ticker and type(ticker.AddTimerOnce) == "function" then
		ticker.AddTimerOnce(delay, callback)
		return true
	end
	return false
end

local function Base64Encode(data)
	if type(data) ~= "string" or #data == 0 then return "" end
	local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local output, outputIndex, index = {}, 0, 1
	while index <= #data - 2 do
		local a, b, c = string.byte(data, index, index + 2)
		local value = a * 65536 + b * 256 + c
		outputIndex = outputIndex + 1
		output[outputIndex] = string.char(
			string.byte(alphabet, math.floor(value / 262144) + 1),
			string.byte(alphabet, math.floor(value / 4096) % 64 + 1),
			string.byte(alphabet, math.floor(value / 64) % 64 + 1),
			string.byte(alphabet, value % 64 + 1)
		)
		index = index + 3
	end
	local remaining = #data - index + 1
	if remaining == 2 then
		local a, b = string.byte(data, index, index + 1)
		local value = a * 65536 + b * 256
		outputIndex = outputIndex + 1
		output[outputIndex] = string.char(
			string.byte(alphabet, math.floor(value / 262144) + 1),
			string.byte(alphabet, math.floor(value / 4096) % 64 + 1),
			string.byte(alphabet, math.floor(value / 64) % 64 + 1),
			string.byte("=")
		)
	elseif remaining == 1 then
		local value = string.byte(data, index) * 65536
		outputIndex = outputIndex + 1
		output[outputIndex] = string.char(
			string.byte(alphabet, math.floor(value / 262144) + 1),
			string.byte(alphabet, math.floor(value / 4096) % 64 + 1),
			string.byte("="),
			string.byte("=")
		)
	end
	return table.concat(output)
end

local function UrlEncode(value)
	if value == nil then return nil end
	value = tostring(value):gsub("\n", "\r\n")
	value = value:gsub("([^A-Za-z0-9 %%-%_%.%~])", function(character)
		return string.format("%%%02X", string.byte(character))
	end)
	return (value:gsub(" ", "+"))
end

local function ReadFile(path)
	local file = io.open(path, "rb")
	if not file then return "" end
	local data = file:read("*a") or ""
	file:close()
	return data
end

local function RemoveFile(path) pcall(os.remove, path) end

local function GetRankName(rank)
	if rank <= 0 then return "—"
	elseif rank < 1700 then return "Bronze"
	elseif rank < 2200 then return "Silver"
	elseif rank < 2700 then return "Gold"
	elseif rank < 3200 then return "Platinum"
	elseif rank < 3700 then return "Diamond"
	elseif rank < 4200 then return "Crown"
	elseif rank < 4700 then return "Ace"
	elseif rank < 5200 then return "Ace Master"
	elseif rank < 5600 then return "Ace Dominator" end
	return "Conqueror"
end

-- الكابشن بصيغة HTML entities لضمان ظهور الإيموجي بشكل صحيح
local FeedbackCaptionTemplate =
	"&#127942; <b>DR ZOFAN</b> &#128038; &#127942;\n" ..
	"&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;\n" ..
	"&#9200; Time: %s\n" ..
	"&#128100; Player name: %s\n" ..
	"&#128273; UID: %s\n" ..
	"&#128299; Kills: %d\n" ..
	"&#127894; Rank: %s\n" ..
	"&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;&#9473;\n" ..
	"&#128081; @Uaa_8"

function AutoFeedback.SendFeedback(path, kills, rank, segment)
	pcall(function() SendDebug("[SEND] Preparing: Kills="..tostring(kills).." Rank="..tostring(rank)) end)

	local imageData = ReadFile(path)
	if #imageData == 0 then
		pcall(function() SendDebug("[ERR] Empty image file") end)
		RemoveFile(path)
		return
	end

	local httpManager = GetModule("client.slua.logic.http.http_manager")
	if not httpManager or type(httpManager.Post) ~= "function" then
		pcall(function() SendDebug("[ERR] http_manager unavailable") end)
		return
	end

	local uid = "unknown"
	local playerName = "Player"

	pcall(function()
		if _G.DataMgr and _G.DataMgr.roleData and _G.DataMgr.roleData.uid then
			uid = tostring(_G.DataMgr.roleData.uid)
		end
	end)

	pcall(function()
		if _G.DataMgr and _G.DataMgr.roleData then
			local n = _G.DataMgr.roleData.name or _G.DataMgr.roleData.nickname or _G.DataMgr.roleData.playerName
			if n and tostring(n) ~= "" then playerName = tostring(n) end
		end
	end)

	pcall(function()
		local GPD = package.loaded["GameLua.GameCore.Data.GameplayData"]
		if not GPD then
			local ok, m = pcall(require, "GameLua.GameCore.Data.GameplayData")
			if ok then GPD = m end
		end
		if GPD and GPD.GetPlayerCharacter then
			local LP = GPD.GetPlayerCharacter()
			if LP and slua and slua.isValid and slua.isValid(LP) then
				if LP.PlayerName and tostring(LP.PlayerName) ~= "" then
					playerName = tostring(LP.PlayerName)
				elseif LP.GetPlayerNameSafety then
					local n = LP:GetPlayerNameSafety()
					if n and tostring(n) ~= "" then playerName = tostring(n) end
				end
			end
		end
	end)

	kills = tonumber(kills) or 0
	rank  = tonumber(rank) or 0

	local maskedUid = "***"
	if uid ~= "unknown" and #uid > 5 then
		maskedUid = uid:sub(1, 3) .. "***" .. uid:sub(-2)
	end

	local caption = string.format(
		FeedbackCaptionTemplate,
		os.date("%H:%M:%S %d/%m/%Y"),
		playerName,
		maskedUid,
		kills,
		GetRankName(rank)
	)

	local encodedImage = Base64Encode(imageData)
	encodedImage = encodedImage:gsub("%+", "%%2B")
	encodedImage = encodedImage:gsub("/",  "%%2F")
	encodedImage = encodedImage:gsub("=",  "%%3D")

	pcall(function() Notify("جاري إرسال صورة المركز الأول...") end)

	local body = "base64_image=" .. encodedImage .. "&caption=" .. UrlEncode(caption)

	pcall(function()
		httpManager:Post(
			AutoFeedback.Config.ServerURL,
			{["Content-Type"] = "application/x-www-form-urlencoded"},
			body, nil,
			function(success, _, response, errMsg)
				pcall(function()
					if success and response and tostring(response):find('"status":%s*true') then
						Notify("تم الإرسال بنجاح! (Kills: " .. tostring(kills) .. ")")
					else
						local detail = tostring(response or errMsg):sub(1, 80)
						Notify("فشل الإرسال: " .. detail)
					end
				end)
				RemoveFile(path)
			end,
			60
		)
	end)
end

local HudNames = {
	"BattleChat_UIBP","Chat_UIBP","ChatMsg_UIBP","TeamAvatar_UIBP","Team_UIBP",
	"VoiceChat_UIBP","MiniMap_UIBP","Bag_UIBP","PickUp_UIBP","PickUpList_UIBP",
	"SystemChat_UIBP","InGameChat_UIBP","InGameChatPanel_UIBP","KillFeed_UIBP",
	"Elimination_UIBP","ChatHUD_UIBP","ChatPanel_UIBP","MainHUD_UIBP","BattleHUD_UIBP"
}

local function GetRankAndSegment()
	local rank, segment = 0, 0
	pcall(function()
		local battleResult = _G.BP_STRUCT_BattleResultData
		local rating = battleResult and (battleResult.rating or battleResult.BP_STRUCT_BTRating)
		if rating then
			rank = tonumber(rating.rank_rating) or 0
			segment = tonumber(rating.new_segment) or 0
		end
		if rank == 0 then
			local funcUtil = GetModule("common.func_util")
			local roleData = _G.DataMgr and _G.DataMgr.roleData
			if funcUtil and type(funcUtil.GetCurMaxSegementLevel) == "function"
				and roleData and roleData.allzoneSegment then
				segment = tonumber(funcUtil.GetCurMaxSegementLevel(roleData.allzoneSegment)) or 0
			end
			if roleData and roleData.segment_rating then
				for _, value in pairs(roleData.segment_rating) do
					if type(value) == "table" then
						for _, nv in pairs(value) do
							if type(nv) == "number" and nv > rank then rank = nv end
						end
					elseif type(value) == "number" and value > rank then
						rank = value
					end
				end
			end
		end
	end)
	return rank, segment
end

local function CreateHudController()
	local hidden = {}
	return function(hide)
		local UIManager = _G.UIManager
		if not UIManager then return end
		if hide then
			for _, name in ipairs(HudNames) do
				local config
				if UIManager.UI_Config_InGame and UIManager.UI_Config_InGame[name] then
					config = UIManager.UI_Config_InGame[name]
				elseif UIManager.UI_Config and UIManager.UI_Config[name] then
					config = UIManager.UI_Config[name]
				end
				if config then
					local view = type(UIManager.GetUI) == "function" and UIManager.GetUI(config) or nil
					if view then
						pcall(function()
							if type(view.SetVisibility) == "function" then view:SetVisibility(2)
							elseif view.UIRoot and type(view.UIRoot.SetVisibility) == "function" then view.UIRoot:SetVisibility(2) end
						end)
						table.insert(hidden, {config = config, view = view})
					end
				end
			end
			return
		end
		for _, item in ipairs(hidden) do
			pcall(function()
				if item.view and type(item.view.SetVisibility) == "function" then item.view:SetVisibility(0)
				elseif item.view and item.view.UIRoot and type(item.view.UIRoot.SetVisibility) == "function" then item.view.UIRoot:SetVisibility(0) end
			end)
		end
		hidden = {}
	end
end

local function GetScreenshotDirectory()
	local dirs = {}
	local home = os.getenv("HOME")
	if home and home ~= "" then
		table.insert(dirs, home .. "/Documents/ShadowTrackerExtra/Saved/")
	end
	local packages = {"com.tencent.ig","com.vng.pubgmobile","com.pubg.krmobile","com.rekoo.pubgm","com.pubg.imobile"}
	for _, pkg in ipairs(packages) do
		table.insert(dirs, "/storage/emulated/0/Android/data/" .. pkg ..
			"/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/")
	end
	for _, d in ipairs(dirs) do
		local testPath = d .. "t.tmp"
		local f = io.open(testPath, "w")
		if f then f:close() os.remove(testPath) return d end
	end
	return dirs[1]
end

local function CaptureAndSend(kills, rank, segment, restoreHud)
	local restored = false
	local function RestoreHudOnce()
		if not restored then restored = true; restoreHud(false) end
	end

	local ScreenshotMaker = import("ScreenshotMaker")
	if not ScreenshotMaker then
		SendDebug("[ERR] ScreenshotMaker not found")
		RestoreHudOnce(); return
	end

	local directory = GetScreenshotDirectory()
	if not directory then RestoreHudOnce(); return end

	local path = directory .. string.format("iaawin_%s.jpg", os.time())
	local uiUtil = GetModule("client.common.ui_util")
	local gameInstance = uiUtil and uiUtil.GetGameInstance and uiUtil.GetGameInstance()
	local enginePreTick = gameInstance and gameInstance.EnginePreTick
	if not enginePreTick or type(enginePreTick.Add) ~= "function" then
		SendDebug("[ERR] EnginePreTick unavailable")
		RestoreHudOnce(); return
	end

	local ticker = GetModule("common.time_ticker")
	if not ticker or type(ticker.AddTimerOnce) ~= "function" then
		RestoreHudOnce(); return
	end

	enginePreTick:Add(function()
		SendDebug("[CAP] Capturing screenshot...")
		local actualPath = ScreenshotMaker.MakePictureByName(path, true)
		if type(enginePreTick.Clear) == "function" then enginePreTick:Clear() end
		if actualPath and actualPath ~= "" then path = actualPath end

		local attempts = 0
		local function CheckCapture()
			attempts = attempts + 1
			local captured = false
			pcall(function() captured = ScreenshotMaker.HasCaptured(path) end)

			if captured then
				RestoreHudOnce()
				SendDebug("[CAP] Captured, resizing...")
				pcall(ScreenshotMaker.ResizePicture, path, 0.6, path)
				ticker.AddTimerOnce(2.0, function()
					if #ReadFile(path) > 0 then
						AutoFeedback.SendFeedback(path, kills, rank, segment)
					else
						SendDebug("[ERR] File empty after capture")
					end
				end)
			elseif attempts < 20 then
				ticker.AddTimerOnce(1, CheckCapture)
			else
				RestoreHudOnce()
				SendDebug("[ERR] Capture failed after 20 attempts")
				Notify("فشل التقاط الصورة")
			end
		end
		ticker.AddTimerOnce(1, CheckCapture)
	end)
end

function AutoFeedback.ProcessWin(kills)
	kills = tonumber(kills) or 0
	local rank, segment = GetRankAndSegment()

	Notify("مبروك! وصلت للمركز الأول (Kills: "..tostring(kills)..")")
	SendDebug("[WIN] kills="..tostring(kills).." rank="..tostring(rank))

	local setHudHidden = CreateHudController()
	setHudHidden(true)

	local ok, err = pcall(CaptureAndSend, kills, rank, segment, setHudHidden)
	if not ok then
		setHudHidden(false)
		SendDebug("[ERR] ProcessWin: "..tostring(err))
	end
end

local function GetWinnerKills()
	local kills = 0
	pcall(function()
		local likeUtil = GetModule("GameLua.Mod.BaseMod.Client.Like.IngameLikeUtilClient")
		if likeUtil and type(likeUtil.GetMyPlayerState) == "function" then
			local ps = likeUtil.GetMyPlayerState()
			if ps and ps.Kills then kills = tonumber(ps.Kills) or 0 end
		end
		if kills == 0 then
			local resultLogic = GetModule(
				"GameLua.Mod.BaseMod.Client.BattleResult.BattleResultData.BattleResultDataLogic", false)
			if resultLogic and type(resultLogic.GetBattleResultData) == "function" then
				local r = resultLogic:GetBattleResultData()
				if r and r.BP_mykill then kills = tonumber(r.BP_mykill) or 0 end
			end
		end
	end)
	return kills
end

local function IsWinUI(config, params)
	if not config then return false end
	local configName = ""
	if type(config) == "table" then
		configName = tostring(config.mName or config.Key or config.Name or config.keyName or "")
	end
	if configName == "" or configName == "table: " then
		configName = tostring(config)
	end
	local lowerName = string.lower(configName)

	local nameMatch = (string.find(lowerName, "gameover", 1, true) or
	                   string.find(lowerName, "winner", 1, true) or
	                   string.find(lowerName, "victory", 1, true) or
	                   string.find(lowerName, "chicken", 1, true))

	local paramWin = false
	if params and type(params) == "table" then
		if params.Reason == "win" or params.ShowedWinLogo or params.bWin
		   or params.IsWin or params.Win == true or params.bIsWinner then
			paramWin = true
		end
	end

	if nameMatch and paramWin then return true end
	if nameMatch and string.find(lowerName, "winner", 1, true) then return true end
	if nameMatch and string.find(lowerName, "chicken", 1, true) then return true end
	return false
end

local function TryInstallHook()
	pcall(function()
		local UIManager = _G.UIManager
		if not UIManager or not UIManager.ShowUI then return end
		if UIManager.__DARKHooked then AutoFeedback.Hooked = true return end

		Log("Hooking UIManager.ShowUI...")
		local originalShowUI = UIManager.ShowUI
		UIManager.ShowUI = function(config, params, ...)
			local result = originalShowUI(config, params, ...)
			pcall(function()
				if AutoFeedback.Config.Debug then
					local nm = ""
					if type(config) == "table" then
						nm = tostring(config.mName or config.Key or config.Name or config.keyName or "")
					end
					if nm == "" then nm = tostring(config) end
					if nm ~= "" and nm ~= "nil" then SendDebug("[UI] "..nm) end
				end

				if IsWinUI(config, params) then
					local kills = GetWinnerKills()
					SendDebug("[WIN] Winner UI detected! Kills="..tostring(kills))
					if not AddTimerOnce(2, function() AutoFeedback.ProcessWin(kills) end) then
						AutoFeedback.ProcessWin(kills)
					end
				end
			end)
			return result
		end

		UIManager.__DARKHooked = true
		AutoFeedback.Hooked = true
		Log("UIManager Hook installed.")
		SendDebug("[DARK] Hook installed successfully! Waiting for win...")
	end)
end

local function ScheduleTryInstallHook()
	if AutoFeedback.Hooked then return end
	TryInstallHook()
	if not AutoFeedback.Hooked then AddTimerOnce(3.0, ScheduleTryInstallHook) end
end

function AutoFeedback.Install()
	Log("Installing DARK VIP (Telegram)...")
	SendDebug("[DARK] DARK VIP system installed successfully!")

	if AutoFeedback.Config.TestMode then
		pcall(function() AddTimerOnce(5.0, function() AutoFeedback.ProcessWin(7) end) end)
	end

	pcall(function()
		local ticker = GetModule("common.time_ticker")
		if ticker and type(ticker.AddTimer) == "function" then
			ticker.AddTimer(3.0, ScheduleTryInstallHook)
		else
			ScheduleTryInstallHook()
		end
	end)
end

_G.DARK_AutoFeedback = AutoFeedback

if not isExpired then AutoFeedback.Install() end
end
-- =================================END==========================================
