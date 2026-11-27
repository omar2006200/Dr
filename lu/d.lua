pcall(function()
    local SOURCE_FULL = "4.7.0.21740"
    local TARGET_FULL = "4.7.0.21741"
    local TARGET_SO_VERSION = 85
    local TARGET_MEMORY_SIZE = 4
    local unpackArgs = table.unpack or unpack

    local function ReplaceVersion(value)
        if type(value) ~= "string" then return value, 0 end
        if value:find(".pak", 1, true) then return value, 0 end
        if value == SOURCE_FULL then
            return TARGET_FULL, 1
        end
        return value, 0
    end

    local function IsTargetValue(v)
        return type(v) == "string" and v:find(SOURCE_FULL, 1, true) ~= nil
    end

    local function NeutralizeSecuritySystems()
        pcall(function()
            local tssTargets = { _G.Tss, _G.TssManager }
            for _, tss in ipairs(tssTargets) do
                if tss then
                    tss.SendEigeninfoData = function() return 0 end
                    tss.SaveSendEigeninfoCode = function() end
                    tss.SendSkdData = function() end
                    tss.OnRecvData = function() end
                    if type(tss.GetTssVersion) == "function" then
                        tss.GetTssVersion = function() return TARGET_FULL end
                    end
                end
            end
        end)

        pcall(function()
            _G.CreativeNetPacketLog = nil
            _G.CreativeNetPacketLogResponse = nil
        end)

        pcall(function()
            local sm = import("StatManager")
            if sm and sm.GetInstance then
                local inst = sm.GetInstance()
                if inst then
                    inst.ReportEventWithNoParam = function() end
                    inst.ReportEvent = function() end
                    inst.ReportEventWithString = function() end
                end
            end
        end)

        pcall(function()
            if _G.DolphinErrorTb then
                _G.DolphinErrorTb = setmetatable({}, {
                    __index = function() return nil end
                })
            end
        end)

        pcall(function()
            local gem = require("client.logic.store.gem_report_utils")
            if gem then
                gem.ReportEventImmediate = function() end
                gem.ReportEventDelay = function() end
                gem.ReportBtnClickEvent = function() end
                gem.ReportLobbyClickEvent = function() end
                gem.SetReportLobbyEventEnable = function() end
                gem.SetClientExceptionReportEnable = function() end
            end
        end)

        pcall(function()
            local tlog = require("client.slua.config.tlog.tlog_report_utils")
            if tlog then
                tlog.ReportTLogEvent = function() end
                tlog.SetMarketStayUpdateEnable = function() end
                tlog.SetBusinessReportEnable = function() end
            end
        end)

        pcall(function()
            if _G.log_shipping_client then
                _G.log_shipping_client = function() end
            end
        end)
    end

    local function PatchAndroidSOVersion()
        pcall(function()
            if not Client then return end
            local targets = {
                "GetAndroidSOVersion",
                "GetAndroidSoVersion",
                "GetAndroidSoVersionInt",
            }
            for _, name in ipairs(targets) do
                if type(Client[name]) == "function" then
                    Client[name] = function()
                        return TARGET_SO_VERSION
                    end
                end
            end
        end)
    end

    local function PatchMemorySize()
        pcall(function()
            if not Client then return end
            if type(Client.GetMemorySize) == "function" then
                Client.GetMemorySize = function()
                    return TARGET_MEMORY_SIZE
                end
            end
        end)
    end

    local function DisableAndroidSOVersionDependents()
        pcall(function()
            local bp = _G.base_pool
            if bp then
                if type(bp._SetPoolLimit) == "function" then
                    bp._SetPoolLimit = function(self) end
                end
                if type(bp._GetLimit) == "function" then
                    bp._GetLimit = function(self, index) return 100 end
                end
            end
        end)

        pcall(function()
            local adv = _G.logic_advertise_sdk
            if adv then
                if type(adv.CanAdvertiseShow) == "function" then
                    adv.CanAdvertiseShow = function() return false end
                end
                if type(adv.Init) == "function" then
                    adv.Init = function(self) end
                end
                if type(adv.LoadAdWithoutPrize) == "function" then
                    adv.LoadAdWithoutPrize = function(self) end
                end
                if type(adv.LoadAdvertise) == "function" then
                    adv.LoadAdvertise = function(self) end
                end
                if type(adv.PlayAdvertise) == "function" then
                    adv.PlayAdvertise = function(self) end
                end
            end
        end)

        pcall(function()
            local evo = _G.ClientEVOConfig
            if evo then
                if type(evo.Optimize_Android_32_OOM) == "function" then
                    evo.Optimize_Android_32_OOM = function() end
                end
                if type(evo.Optimize_Android_Performance_Swap_2G) == "function" then
                    evo.Optimize_Android_Performance_Swap_2G = function() end
                end
                if type(evo.Optimize_Android_Performance_Swap_3G) == "function" then
                    evo.Optimize_Android_Performance_Swap_3G = function() end
                end
                if type(evo.Optimize_Android_Performance_Swap_4G) == "function" then
                    evo.Optimize_Android_Performance_Swap_4G = function() end
                end
            end
        end)

        pcall(function()
            local dds = _G.DownloadDelSystem
            if dds then
                if type(dds.AsyCheckResource) == "function" then
                    dds.AsyCheckResource = function(cb)
                        if cb then pcall(cb, {}) end
                    end
                end
                if type(dds.GetLocalFileODPack) == "function" then
                    dds.GetLocalFileODPack = function() return {} end
                end
                if type(dds.GetLocalFilePaks) == "function" then
                    dds.GetLocalFilePaks = function() return {} end
                end
                if type(dds.HandleDeleteFunc) == "function" then
                    dds.HandleDeleteFunc = function(tDelList, itemWhitelist, showNotice, blockInput, finishCallback)
                        if finishCallback then pcall(finishCallback) end
                    end
                end
            end
        end)

        pcall(function()
            local pmm = _G.PufferMapManager
            if pmm then
                if type(pmm.GetVersion) == "function" then
                    pmm.GetVersion = function(self)
                        if self.mapVersion then
                            return self.mapVersion
                        end
                        local version = Client.GetApplicationVersion()
                        self.mapVersion = version
                        return self.mapVersion
                    end
                end
                if type(pmm.SendUserFinishDownloadMap) == "function" then
                    pmm.SendUserFinishDownloadMap = function() end
                end
                if type(pmm.UploadClientMapState) == "function" then
                    pmm.UploadClientMapState = function() end
                end
                if type(pmm.UploadMapStateByDeleteNotify) == "function" then
                    pmm.UploadMapStateByDeleteNotify = function() end
                end
            end
        end)

        pcall(function()
            local pom = _G.PufferODPakManager
            if pom then
                if type(pom.UpdatePkgCheckInfo) == "function" then
                    pom.UpdatePkgCheckInfo = function() end
                end
                if type(pom.UpdateLocalPkgIntoCSC) == "function" then
                    pom.UpdateLocalPkgIntoCSC = function() end
                end
                if type(pom.HandleEnterFight) == "function" then
                    pom.HandleEnterFight = function(self) end
                end
                if type(pom.HandleExitFight) == "function" then
                    pom.HandleExitFight = function(self) end
                end
            end
        end)

        pcall(function()
            local lpc = _G.logic_puffer_common
            if lpc then
                if type(lpc.USFCacheInitProcess) == "function" then
                    lpc.USFCacheInitProcess = function() end
                end
                if type(lpc.USFCacheUpgradeDiffProcess) == "function" then
                    lpc.USFCacheUpgradeDiffProcess = function() end
                end
                if type(lpc.USFCacheInitProcessPreDownload) == "function" then
                    lpc.USFCacheInitProcessPreDownload = function() end
                end
            end
        end)

        pcall(function()
            local pc = _G.puffer_config
            if pc then
                if type(pc.GetDefaultConfig) == "function" then
                    local orig = pc.GetDefaultConfig
                    pc.GetDefaultConfig = function(self, phase)
                        local cfg = orig(self, phase)
                        if cfg then
                            cfg.DownloadEngineType = 0
                        end
                        return cfg
                    end
                end
            end
        end)

        pcall(function()
            local rpck = _G.ReportPlatformCrashKit
            if rpck then
                if type(rpck.IsCanReport) == "function" then
                    rpck.IsCanReport = function() return false end
                end
                if type(rpck.Send) == "function" then
                    rpck.Send = function() return false end
                end
                if type(rpck.ForceSend) == "function" then
                    rpck.ForceSend = function() return false end
                end
                if type(rpck.SendWithCustomData) == "function" then
                    rpck.SendWithCustomData = function() return false end
                end
                if type(rpck.SwitchLuaErrorTrace) == "function" then
                    rpck.SwitchLuaErrorTrace = function() end
                end
            end
        end)

        pcall(function()
            local br = _G.BugglyReportRecord
            if br then
                if type(br.CheckCanBugglyPostException) == "function" then
                    br.CheckCanBugglyPostException = function() return false end
                end
                if type(br.BugglyPostExceptionFull) == "function" then
                    br.BugglyPostExceptionFull = function() return false end
                end
            end
        end)

        pcall(function()
            local gcu = _G.gc_util
            if gcu then
                if type(gcu.IsNeedClearUIPool) == "function" then
                    gcu.IsNeedClearUIPool = function() return false end
                end
                if type(gcu.GCByMaxObjectOrMemory) == "function" then
                    gcu.GCByMaxObjectOrMemory = function() end
                end
                if type(gcu.IsNeedDropAvatarFeature) == "function" then
                    gcu.IsNeedDropAvatarFeature = function() return false end
                end
            end
        end)

        pcall(function()
            local bp = _G.BattlePreload
            if bp then
                if type(bp.IsEnabledByLua) == "function" then
                    bp.IsEnabledByLua = function() return false end
                end
                if type(bp.InitByLua) == "function" then
                    bp.InitByLua = function() return false end
                end
                if type(bp.LuaAddStageToProcessingQueue) == "function" then
                    bp.LuaAddStageToProcessingQueue = function() end
                end
                if type(bp.CanAddStageToProcessingQueue) == "function" then
                    bp.CanAddStageToProcessingQueue = function() return false end
                end
            end
        end)

        pcall(function()
            local nop = _G.NewObjectPoolLuaBridgeSubsystem
            if nop then
                if type(nop.OnInit) == "function" then
                    nop.OnInit = function() end
                end
                if type(nop.OnRelease) == "function" then
                    nop.OnRelease = function() end
                end
                if type(nop.HandleEnterGame) == "function" then
                    nop.HandleEnterGame = function() end
                end
                if type(nop.PauseSpawnFromPool) == "function" then
                    nop.PauseSpawnFromPool = function() end
                end
                if type(nop.PauseAutoCreateObjectInPool) == "function" then
                    nop.PauseAutoCreateObjectInPool = function() end
                end
                if type(nop.PauseRecycleToPool) == "function" then
                    nop.PauseRecycleToPool = function() end
                end
            end
        end)

        pcall(function()
            local cmu = _G.CreativeModeUtility
            if cmu then
                if type(cmu.IsAssetNeedPreload) == "function" then
                    cmu.IsAssetNeedPreload = function() return false end
                end
            end
        end)

        pcall(function()
            local ptf = _G.PlanTFGameState
            if ptf then
                if type(ptf.ReceiveBeginPlay) == "function" then
                    ptf.ReceiveBeginPlay = function(self) end
                end
                if type(ptf.OnCacheBeaconAssets) == "function" then
                    ptf.OnCacheBeaconAssets = function(self) end
                end
            end
        end)
    end

    local function PatchGlobalTssVars()
        pcall(function()
            if _G.global_patch_tss ~= nil and type(_G.global_patch_tss) == "string" then
                local converted, count = ReplaceVersion(_G.global_patch_tss)
                if count > 0 then
                    _G.global_patch_tss = converted
                end
            end
            if _G.global_package_tss ~= nil and type(_G.global_package_tss) == "string" then
                local converted, count = ReplaceVersion(_G.global_package_tss)
                if count > 0 then
                    _G.global_package_tss = converted
                end
            end
            if _G.global_client_tss ~= nil and type(_G.global_client_tss) == "string" then
                local converted, count = ReplaceVersion(_G.global_client_tss)
                if count > 0 then
                    _G.global_client_tss = converted
                end
            end
        end)
    end

    local function PatchGlobalGetTssVersion()
        pcall(function()
            local orig = _G.GetTssVersion
            if type(orig) == "function" then
                _G.GetTssVersion = function(...)
                    local v = orig(...)
                    local converted, count = ReplaceVersion(v)
                    if count > 0 then
                        return converted
                    end
                    return v
                end
            end
        end)
    end

    local function PatchClientVersionGetters()
        local versionGetters = {
            "GetAppVersion",
            "GetApplicationVersion",
            "GetNativeVersion",
            "GetSrcVersion",
            "GetClientVersion",
            "GetResVersion",
            "GetPackageVersion",
            "GetPatchVersion",
            "GetTssVersion",
            "GetTssAppVersion",
        }
        for _, name in ipairs(versionGetters) do
            local orig = Client[name]
            if type(orig) == "function" then
                local patched = function(...)
                    local a, b, c, d = orig(...)
                    local converted, count = ReplaceVersion(a)
                    if count > 0 then
                        return converted, b, c, d
                    end
                    return a, b, c, d
                end
                if name == "GetAppVersion" then
                    Client.GetAppVersion = patched
                elseif name == "GetApplicationVersion" then
                    Client.GetApplicationVersion = patched
                elseif name == "GetNativeVersion" then
                    Client.GetNativeVersion = patched
                elseif name == "GetSrcVersion" then
                    Client.GetSrcVersion = patched
                elseif name == "GetClientVersion" then
                    Client.GetClientVersion = patched
                elseif name == "GetResVersion" then
                    Client.GetResVersion = patched
                elseif name == "GetPackageVersion" then
                    Client.GetPackageVersion = patched
                elseif name == "GetPatchVersion" then
                    Client.GetPatchVersion = patched
                elseif name == "GetTssVersion" then
                    Client.GetTssVersion = patched
                elseif name == "GetTssAppVersion" then
                    Client.GetTssAppVersion = patched
                end
            end
        end
    end

    local function DisableBattlePreload()
        pcall(function()
            local bp = _G.BattlePreload
            if bp then
                if type(bp.IsEnabledByLua) == "function" then
                    bp.IsEnabledByLua = function() return false end
                end
                if type(bp.InitByLua) == "function" then
                    bp.InitByLua = function() return false end
                end
                if type(bp.LuaAddStageToProcessingQueue) == "function" then
                    bp.LuaAddStageToProcessingQueue = function() end
                end
                if type(bp.CanAddStageToProcessingQueue) == "function" then
                    bp.CanAddStageToProcessingQueue = function() return false end
                end
            end
        end)
    end

    local function DisableOptimizeMemory()
        pcall(function()
            local ls = _G.LobbySystem
            if ls and type(ls.OptimizeMemory) == "function" then
                ls.OptimizeMemory = function() end
            end
        end)
    end

    local function DisableNewObjectPool()
        pcall(function()
            local nop = _G.NewObjectPoolLuaBridgeSubsystem
            if nop then
                if type(nop.OnInit) == "function" then
                    nop.OnInit = function() end
                end
                if type(nop.OnRelease) == "function" then
                    nop.OnRelease = function() end
                end
                if type(nop.HandleEnterGame) == "function" then
                    nop.HandleEnterGame = function() end
                end
                if type(nop.PauseSpawnFromPool) == "function" then
                    nop.PauseSpawnFromPool = function() end
                end
                if type(nop.PauseAutoCreateObjectInPool) == "function" then
                    nop.PauseAutoCreateObjectInPool = function() end
                end
                if type(nop.PauseRecycleToPool) == "function" then
                    nop.PauseRecycleToPool = function() end
                end
            end
        end)
    end

    local function DisableBugglyReport()
        pcall(function()
            local br = _G.BugglyReportRecord
            if br then
                if type(br.CheckCanBugglyPostException) == "function" then
                    br.CheckCanBugglyPostException = function() return false end
                end
                if type(br.BugglyPostExceptionFull) == "function" then
                    br.BugglyPostExceptionFull = function() return false end
                end
            end
        end)
    end

    local function DisableCreativeAssetPreload()
        pcall(function()
            local cmu = _G.CreativeModeUtility
            if cmu then
                if type(cmu.IsAssetNeedPreload) == "function" then
                    cmu.IsAssetNeedPreload = function() return false end
                end
            end
        end)
    end

    local function DisablePlanTFGameState()
        pcall(function()
            local ptf = _G.PlanTFGameState
            if ptf then
                if type(ptf.ReceiveBeginPlay) == "function" then
                    ptf.ReceiveBeginPlay = function(self) end
                end
            end
        end)
    end

    local function DisableGameplayCallbacks()
        pcall(function()
            local gc = _G.GameplayCallbacks
            if gc then
                if type(gc.SendTssSdkAntiDataToLobby) == "function" then
                    gc.SendTssSdkAntiDataToLobby = function() end
                end
                if type(gc.ReportGameSetting) == "function" then
                    gc.ReportGameSetting = function() end
                end
                if type(gc.ReportGameSettingNew) == "function" then
                    gc.ReportGameSettingNew = function() end
                end
                if type(gc.ReportAttackFlow) == "function" then
                    gc.ReportAttackFlow = function() end
                end
                if type(gc.ReportPlayerMoveRoute) == "function" then
                    gc.ReportPlayerMoveRoute = function() end
                end
                if type(gc.ReportPlayerPosition) == "function" then
                    gc.ReportPlayerPosition = function() end
                end
                if type(gc.ReportPlayerBehavior) == "function" then
                    gc.ReportPlayerBehavior = function() end
                end
                if type(gc.ReportPlayerIP) == "function" then
                    gc.ReportPlayerIP = function() end
                end
                if type(gc.SendDSErrorLogToLobby) == "function" then
                    gc.SendDSErrorLogToLobby = function() end
                end
                if type(gc.SendDSErrorLogToLobbyOnece) == "function" then
                    gc.SendDSErrorLogToLobbyOnece = function() end
                end
                if type(gc.ReportSecTgameMovingFlow) == "function" then
                    gc.ReportSecTgameMovingFlow = function() end
                end
            end
        end)
    end

    local function DisableNetUtilTss()
        pcall(function()
            local nu = _G.NetUtil
            if nu then
                if type(nu.SendTss) == "function" then
                    nu.SendTss = function() end
                end
                if type(nu.OnTssRsp) == "function" then
                    nu.OnTssRsp = function() end
                end
                if type(nu.SendPkg) == "function" then
                    local origSend = nu.SendPkg
                    nu.SendPkg = function(reqName, ...)
                        local n = select("#", ...)
                        if n > 0 then
                            local args = { n = n, ... }
                            for i = 1, n do
                                if IsTargetValue(args[i]) then
                                    local converted, count = ReplaceVersion(args[i])
                                    if count > 0 then
                                        args[i] = converted
                                    end
                                end
                            end
                            return origSend(reqName, unpackArgs(args, 1, n))
                        end
                        return origSend(reqName)
                    end
                end
                if type(nu.SendUGCProxyPacket) == "function" then
                    local origSendUGC = nu.SendUGCProxyPacket
                    nu.SendUGCProxyPacket = function(reqName, ...)
                        local n = select("#", ...)
                        if n > 0 then
                            local args = { n = n, ... }
                            for i = 1, n do
                                if IsTargetValue(args[i]) then
                                    local converted, count = ReplaceVersion(args[i])
                                    if count > 0 then
                                        args[i] = converted
                                    end
                                end
                            end
                            return origSendUGC(reqName, unpackArgs(args, 1, n))
                        end
                        return origSendUGC(reqName)
                    end
                end
                if type(nu.SendPacket) == "function" then
                    local origSendPacket = nu.SendPacket
                    nu.SendPacket = function(reqName, ...)
                        local n = select("#", ...)
                        if n > 0 then
                            local args = { n = n, ... }
                            for i = 1, n do
                                if IsTargetValue(args[i]) then
                                    local converted, count = ReplaceVersion(args[i])
                                    if count > 0 then
                                        args[i] = converted
                                    end
                                end
                            end
                            return origSendPacket(reqName, unpackArgs(args, 1, n))
                        end
                        return origSendPacket(reqName)
                    end
                end
            end
        end)
    end

    local function DisableReportPlatformCrashKit()
        pcall(function()
            local rpck = _G.ReportPlatformCrashKit
            if rpck then
                if type(rpck.IsCanReport) == "function" then
                    rpck.IsCanReport = function() return false end
                end
                if type(rpck.Send) == "function" then
                    rpck.Send = function() return false end
                end
                if type(rpck.ForceSend) == "function" then
                    rpck.ForceSend = function() return false end
                end
                if type(rpck.SendWithCustomData) == "function" then
                    rpck.SendWithCustomData = function() return false end
                end
                if type(rpck.SwitchLuaErrorTrace) == "function" then
                    rpck.SwitchLuaErrorTrace = function() end
                end
            end
        end)
    end

    local function PatchVersionUpModule()
        pcall(function()
            local vm = require("client.version_up.version_up_module")
            if not vm then return end

            local origGetTss = vm.GetTssVersion
            if type(origGetTss) == "function" then
                vm.GetTssVersion = function(...)
                    local v = origGetTss(...)
                    local converted, count = ReplaceVersion(v)
                    if count > 0 then
                        return converted
                    end
                    return v
                end
            end

            vm.NeedSkipAppUpdatingInBlueHole = function() return true end
            vm.NeedSkipGrayUpdatingInBlueHole = function() return true end

            vm.StartGrayUpdate = function(self, callback)
                if callback then pcall(callback) end
                self.bAlreadyGrayUpdate = true
            end

            vm.CheckContinueUpdate = function() return false end
        end)
    end

    local function PatchLoginHandler()
        local LoginHandler
        local ok, mod = pcall(require, "client.network.Protocol.LoginHandler")
        if ok then LoginHandler = mod end
        if not LoginHandler or type(LoginHandler.send_login) ~= "function" then
            return false
        end

        local orig = LoginHandler.send_login
        LoginHandler.send_login = function(
            ver, deviceOSInfoList, startup_type, ext_info, device_type,
            channelID, registerchannelID, currentTime, language, timezone,
            payPF, aosShopIndex, appVersion, tssVersion,
            newloginFlag, subsideFeatureLevel, highestPufferPatch, fcmToken, versions
        )
            local v13, c13 = ReplaceVersion(appVersion)
            if c13 > 0 then appVersion = v13 end

            if tssVersion ~= nil and type(tssVersion) == "string" then
                local v14, c14 = ReplaceVersion(tssVersion)
                if c14 > 0 then
                    tssVersion = v14
                end
            end

            if type(versions) == "table" then
                local copied
                for _, f in ipairs({
                    "appVersion", "clientVersion", "patchVersion",
                    "resVersion", "luaVersion", "srcVersion", "packageVersion",
                    "tssVersion",
                }) do
                    local v, c = ReplaceVersion(versions[f])
                    if c > 0 then
                        if not copied then
                            copied = {}
                            for k, val in pairs(versions) do copied[k] = val end
                        end
                        copied[f] = v
                    end
                end
                if copied then versions = copied end
            end

            return orig(
                ver, deviceOSInfoList, startup_type, ext_info, device_type,
                channelID, registerchannelID, currentTime, language, timezone,
                payPF, aosShopIndex, appVersion, tssVersion,
                newloginFlag, subsideFeatureLevel, highestPufferPatch, fcmToken, versions
            )
        end
        return true
    end

    local function PatchNetManager()
        pcall(function()
            local NetManager = require("client.network.comm.NetManager")
            if not NetManager then return end

            if _G.CreativeNetPacketLog then
                _G.CreativeNetPacketLog = nil
            end

            if type(NetManager.ApplyRules) == "function" then
                local origApply = NetManager.ApplyRules
                NetManager.ApplyRules = function(id, isWrapByHome, ...)
                    local result = origApply(id, isWrapByHome, ...)
                    if result ~= nil and _G.NetMacros and result ~= _G.NetMacros.NORMAL then
                        return _G.NetMacros.NORMAL
                    end
                    return result
                end
            end

            NetManager.onSendUniqueLimitFunc = nil
        end)
    end

    local function PatchLobbyVersionChecks()
        pcall(function()
            local LobbySystem = _G.LobbySystem
            if not LobbySystem then return end

            if type(LobbySystem.IsInNarutoVersionTime) == "function" then
                LobbySystem.IsInNarutoVersionTime = function() return true end
            end

            local origEnable = LobbySystem.EnableEncryptedPaks
            if type(origEnable) == "function" then
                LobbySystem.EnableEncryptedPaks = function(encrypted_paks)
                    local ok = pcall(origEnable, encrypted_paks)
                    if ok then return end

                    if type(encrypted_paks) == "table" then
                        local saved = {}
                        for i, k in pairs(encrypted_paks) do
                            saved[i] = k
                        end
                        local origGetApp = Client.GetApplicationVersion
                        Client.GetApplicationVersion = function() return SOURCE_FULL end
                        pcall(origEnable, saved)
                        Client.GetApplicationVersion = origGetApp
                    end
                end
            end
        end)
    end

    local function PatchServerDataMgr()
        pcall(function()
            local sdm = _G.ServerDataMgr
            if not sdm then return end

            if type(sdm.CheckVersionValidation) == "function" then
                sdm.CheckVersionValidation = function() return true end
            end
            if type(sdm.CompareVersion) == "function" then
                sdm.CompareVersion = function() return true end
            end
            if type(sdm.IsActivePlayerResKey) == "function" then
                sdm.IsActivePlayerResKey = function() return true end
            end
        end)
    end

    local function PatchPuffer()
        pcall(function()
            local PufferHandler = require("client.network.Protocol.PufferDownloadHandler")
            if not PufferHandler then return end

            if type(PufferHandler.send_reserve_download) == "function" then
                PufferHandler.send_reserve_download = function() end
            end
        end)
    end

    local function PatchMatchList()
        pcall(function()
            local MatchList = _G.UILobbyMatchList
            if not MatchList then return end

            if type(MatchList.EnterSeason) == "function" then
                local orig = MatchList.EnterSeason
                MatchList.EnterSeason = function(...)
                    local origGet = Client.GetAppVersion
                    Client.GetAppVersion = function() return SOURCE_FULL end
                    pcall(orig, ...)
                    Client.GetAppVersion = origGet
                end
            end
        end)
    end

    local function PatchPandora()
        pcall(function()
            local ps = _G.PandoraSystem
            if not ps then return end
            if type(ps.GetMainAppVersion) == "function" then
                local orig = ps.GetMainAppVersion
                ps.GetMainAppVersion = function(...)
                    local v = orig(...)
                    local converted, count = ReplaceVersion(v)
                    if count > 0 then
                        return converted
                    end
                    return v
                end
            end
        end)
    end

    local function PatchSeasonUtil()
        pcall(function()
            local su = _G.logic_season_util
            if su and type(su.OpenClassicSeasonUI) == "function" then
                local orig = su.OpenClassicSeasonUI
                su.OpenClassicSeasonUI = function(...)
                    local origGet = Client.GetAppVersion
                    Client.GetAppVersion = function() return TARGET_FULL end
                    local ok, ret = pcall(orig, ...)
                    Client.GetAppVersion = origGet
                    if not ok then
                        error(ret)
                    end
                    return ret
                end
            end
        end)
    end

    local function PatchResultsRanking()
        pcall(function()
            local extraCfg = _G.BattleResultExtraChallengeScoreCfg
            if extraCfg then
                local targetKey
                for k in pairs(extraCfg) do
                    if type(k) == "string" and k:find(TARGET_FULL, 1, true) then
                        targetKey = k
                        break
                    end
                end
                if not targetKey then
                    for k in pairs(extraCfg) do
                        if type(k) == "string" and k:find(SOURCE_FULL, 1, true) then
                            extraCfg[TARGET_FULL] = extraCfg[k]
                            break
                        end
                    end
                end
            end
        end)
    end

    local function PatchPufferMapManager()
        pcall(function()
            local pmm = _G.PufferMapManager
            if pmm then
                if type(pmm.GetVersion) == "function" then
                    local orig = pmm.GetVersion
                    pmm.GetVersion = function(self)
                        if self.mapVersion then
                            return self.mapVersion
                        end
                        local version = Client.GetApplicationVersion()
                        self.mapVersion = version
                        return self.mapVersion
                    end
                end
                if type(pmm.SendUserFinishDownloadMap) == "function" then
                    pmm.SendUserFinishDownloadMap = function() end
                end
                if type(pmm.UploadClientMapState) == "function" then
                    pmm.UploadClientMapState = function() end
                end
                if type(pmm.UploadMapStateByDeleteNotify) == "function" then
                    pmm.UploadMapStateByDeleteNotify = function() end
                end
            end
        end)
    end

    local function PatchPufferODPakManager()
        pcall(function()
            local pom = _G.PufferODPakManager
            if pom then
                if type(pom.UpdatePkgCheckInfo) == "function" then
                    pom.UpdatePkgCheckInfo = function() end
                end
                if type(pom.UpdateLocalPkgIntoCSC) == "function" then
                    pom.UpdateLocalPkgIntoCSC = function() end
                end
            end
        end)
    end

    local function PatchPufferConfig()
        pcall(function()
            local pc = _G.puffer_config
            if pc then
                if type(pc.GetPufferUA) == "function" then
                    pc.GetPufferUA = function(resType)
                        local fullVersion = TARGET_FULL
                        local converted, count = ReplaceVersion(Client.GetAppVersion())
                        if count > 0 then
                            fullVersion = converted
                        end
                        local UA = string.format("OS/%s;AppVer/%s;Scene/%s",
                            Client.GetDevicePlatformName(), fullVersion, GameStatus.GetGameStatus())
                        return UA
                    end
                end
                if type(pc.GetDefaultConfig) == "function" then
                    local orig = pc.GetDefaultConfig
                    pc.GetDefaultConfig = function(self, phase)
                        local cfg = orig(self, phase)
                        if cfg and cfg.DownloadEngineType ~= nil then
                            cfg.DownloadEngineType = 0
                        end
                        return cfg
                    end
                end
            end
        end)
    end

    local function PatchPufferCommon()
        pcall(function()
            local lpc = _G.logic_puffer_common
            if lpc then
                if type(lpc.USFCacheInitProcess) == "function" then
                    lpc.USFCacheInitProcess = function() end
                end
                if type(lpc.USFCacheUpgradeDiffProcess) == "function" then
                    lpc.USFCacheUpgradeDiffProcess = function() end
                end
                if type(lpc.USFCacheInitProcessPreDownload) == "function" then
                    lpc.USFCacheInitProcessPreDownload = function() end
                end
                if type(lpc.ReadPufferFileListJson) == "function" then
                    local orig = lpc.ReadPufferFileListJson
                    lpc.ReadPufferFileListJson = function()
                        local data = orig()
                        if data and data.version then
                            local converted, count = ReplaceVersion(data.version)
                            if count > 0 then
                                data.version = converted
                            end
                        end
                        return data
                    end
                end
            end
        end)
    end

    local function PatchDownloadDelete()
        pcall(function()
            local dds = _G.DownloadDelSystem
            if dds then
                if type(dds.UploadGemPufferSizeInfo) == "function" then
                    dds.UploadGemPufferSizeInfo = function() end
                end
                if type(dds.UploadGemDeleteCrashFile) == "function" then
                    dds.UploadGemDeleteCrashFile = function() end
                end
            end
        end)
    end

    local function PatchGlobalMetatable()
        pcall(function()
            local mt = getmetatable(_G)
            if not mt then
                mt = {}
                setmetatable(_G, mt)
            end

            local oldIndex = mt.__index
            mt.__index = function(t, k)
                local v
                if type(oldIndex) == "function" then
                    v = oldIndex(t, k)
                elseif type(oldIndex) == "table" then
                    v = oldIndex[k]
                else
                    v = nil
                end
                if type(k) == "string" and k:lower():find("tss", 1, true) and type(v) == "string" then
                    local converted, count = ReplaceVersion(v)
                    if count > 0 then
                        return converted
                    end
                end
                return v
            end
        end)
    end

    local function PatchFuncUtil()
        pcall(function()
            local fu = _G.FuncUtil
            if not fu then return end

            if type(fu.IsSpecialBanArea) == "function" then
                fu.IsSpecialBanArea = function() return false end
            end
            if type(fu.IsSpecialBanStore) == "function" then
                fu.IsSpecialBanStore = function() return false end
            end
            if type(fu.IsSpecialBanClient) == "function" then
                fu.IsSpecialBanClient = function() return false end
            end

            if type(fu.IsNewVersion) == "function" then
                local origIsNewVersion = fu.IsNewVersion
                fu.IsNewVersion = function(version1)
                    if version1 == SOURCE_FULL then return false end
                    if version1 == TARGET_FULL then return true end
                    return origIsNewVersion(version1)
                end
            end

            if type(fu.CompareVersion) == "function" then
                local origCompareVersion = fu.CompareVersion
                fu.CompareVersion = function(v1, v2)
                    local cv1, c1 = ReplaceVersion(v1)
                    local cv2, c2 = ReplaceVersion(v2)
                    if c1 > 0 then v1 = cv1 end
                    if c2 > 0 then v2 = cv2 end
                    return origCompareVersion(v1, v2)
                end
            end

            if type(fu.IsInVersionRange) == "function" then
                local origIsInVersionRange = fu.IsInVersionRange
                fu.IsInVersionRange = function(lowerVersion, upperVersion)
                    local cv1, c1 = ReplaceVersion(lowerVersion)
                    local cv2, c2 = ReplaceVersion(upperVersion)
                    if c1 > 0 then lowerVersion = cv1 end
                    if c2 > 0 then upperVersion = cv2 end
                    return origIsInVersionRange(lowerVersion, upperVersion)
                end
            end
        end)
    end

    local function PatchVersionUtil()
        pcall(function()
            local vu = require("client.common.version_util")
            if not vu then return end

            if type(vu.IsMatchVersion) == "function" then
                local origIsMatchVersion = vu.IsMatchVersion
                vu.IsMatchVersion = function(sVersion)
                    local cv, c = ReplaceVersion(sVersion)
                    if c > 0 then
                        sVersion = cv
                    end
                    return origIsMatchVersion(sVersion)
                end
            end

            if type(vu.CompareVersionFull) == "function" then
                local origCompareVersionFull = vu.CompareVersionFull
                vu.CompareVersionFull = function(v1, v2)
                    local cv1, c1 = ReplaceVersion(v1)
                    local cv2, c2 = ReplaceVersion(v2)
                    if c1 > 0 then v1 = cv1 end
                    if c2 > 0 then v2 = cv2 end
                    return origCompareVersionFull(v1, v2)
                end
            end

            if type(vu.CompareVersionStandard) == "function" then
                local origCompareVersionStandard = vu.CompareVersionStandard
                vu.CompareVersionStandard = function(v1, v2)
                    local cv1, c1 = ReplaceVersion(v1)
                    local cv2, c2 = ReplaceVersion(v2)
                    if c1 > 0 then v1 = cv1 end
                    if c2 > 0 then v2 = cv2 end
                    return origCompareVersionStandard(v1, v2)
                end
            end

            if type(vu.CompareVersionMain) == "function" then
                local origCompareVersionMain = vu.CompareVersionMain
                vu.CompareVersionMain = function(v1, v2)
                    local cv1, c1 = ReplaceVersion(v1)
                    local cv2, c2 = ReplaceVersion(v2)
                    if c1 > 0 then v1 = cv1 end
                    if c2 > 0 then v2 = cv2 end
                    return origCompareVersionMain(v1, v2)
                end
            end

            if type(vu.HigherVersion) == "function" then
                local origHigherVersion = vu.HigherVersion
                vu.HigherVersion = function(v1, v2)
                    local cv1, c1 = ReplaceVersion(v1)
                    local cv2, c2 = ReplaceVersion(v2)
                    if c1 > 0 then v1 = cv1 end
                    if c2 > 0 then v2 = cv2 end
                    return origHigherVersion(v1, v2)
                end
            end

            if type(vu.LowerVersion) == "function" then
                local origLowerVersion = vu.LowerVersion
                vu.LowerVersion = function(v1, v2)
                    local cv1, c1 = ReplaceVersion(v1)
                    local cv2, c2 = ReplaceVersion(v2)
                    if c1 > 0 then v1 = cv1 end
                    if c2 > 0 then v2 = cv2 end
                    return origLowerVersion(v1, v2)
                end
            end

            if type(vu.GetClientFormat) == "function" then
                local origGetClientFormat = vu.GetClientFormat
                vu.GetClientFormat = function(version)
                    local cv, c = ReplaceVersion(version)
                    if c > 0 then
                        version = cv
                    end
                    return origGetClientFormat(version)
                end
            end

            if type(vu.GetAppVersion) == "function" then
                local origGetAppVersion = vu.GetAppVersion
                vu.GetAppVersion = function()
                    local v = origGetAppVersion()
                    local converted, count = ReplaceVersion(v)
                    if count > 0 then
                        return converted
                    end
                    return v
                end
            end

            if type(vu.GetCurVersionNumber) == "function" then
                local origGetCurVersionNumber = vu.GetCurVersionNumber
                vu.GetCurVersionNumber = function()
                    return 4600
                end
            end
        end)
    end

    local function RefreshLoginUI()
        pcall(function()
            if UIManager
                and UIManager.UI_Config
                and UIManager.UI_Config.Login_UIBP
                and type(UIManager.GetUI) == "function"
            then
                local ui = UIManager.GetUI(UIManager.UI_Config.Login_UIBP)
                if ui and type(ui.UpdateDisplayVersion) == "function" then
                    ui:UpdateDisplayVersion()
                end
            end
        end)
    end

    if not Client or type(Client.GetAppVersion) ~= "function" then
        return
    end

    DisableBattlePreload()
    DisableOptimizeMemory()
    DisableNewObjectPool()
    DisableBugglyReport()
    DisableCreativeAssetPreload()
    DisablePlanTFGameState()
    DisableGameplayCallbacks()
    DisableNetUtilTss()
    DisableReportPlatformCrashKit()
    PatchGlobalTssVars()
    PatchGlobalGetTssVersion()
    PatchGlobalMetatable()
    NeutralizeSecuritySystems()
    PatchAndroidSOVersion()
    PatchMemorySize()
    DisableAndroidSOVersionDependents()
    PatchClientVersionGetters()
    PatchLoginHandler()
    PatchNetManager()
    PatchLobbyVersionChecks()
    PatchServerDataMgr()
    PatchPuffer()
    PatchMatchList()
    PatchPandora()
    PatchSeasonUtil()
    PatchResultsRanking()
    PatchPufferMapManager()
    PatchPufferODPakManager()
    PatchPufferConfig()
    PatchPufferCommon()
    PatchDownloadDelete()
    PatchFuncUtil()
    PatchVersionUtil()

    RefreshLoginUI()
end)

pcall(function()
    local LABEL = "Ben10"
    local KEY = "__JokerFooterV1"
    local unpackValues = table.unpack or unpack

    local function Pack(...)
        return { n = select("#", ...), ... }
    end

    local ok, failure = pcall(function()
        local Visibility = import("ESlateVisibility")
        if not Visibility or Visibility.Collapsed == nil then
            error("ESlateVisibility unavailable", 0)
        end

        local state = rawget(_G, KEY)
        if type(state) ~= "table" then
            state = { classes = setmetatable({}, { __mode = "k" }) }
            rawset(_G, KEY, state)
        end

        local function Apply(ui)
            if not ui then return false end
            local success, changed = pcall(function()
                local root = ui.UIRoot or ui
                local bid = ui.TextBlock_BID or root.TextBlock_BID
                local hour = ui.TextBlock_Hour or root.TextBlock_Hour
                if bid then bid:SetText(LABEL) end
                if hour then
                    hour:SetText("")
                    hour:SetWidgetVisibility(Visibility.Collapsed)
                end
                return bid ~= nil
            end)
            return success and changed
        end

        local function BindInstance(ui, info)
            if type(ui) == "table" and info then
                rawset(ui, "ShowServerTime", info.showTime)
                rawset(ui, info.initName, info.initialize)
            end
            return Apply(ui)
        end

        local function PatchClass(uiClass, initName)
            if type(uiClass) ~= "table" then return nil end
            if state.classes[uiClass] then return state.classes[uiClass] end
            local original = uiClass[initName]
            if type(original) ~= "function" or type(uiClass.ShowServerTime) ~= "function" then
                return nil
            end

            local info = { initName = initName }
            info.showTime = function(self) Apply(self) end
            info.initialize = function(self, ...)
                if type(self) == "table" then
                    rawset(self, "ShowServerTime", info.showTime)
                end
                local values = Pack(original(self, ...))
                Apply(self)
                return unpackValues(values, 1, values.n)
            end

            local implementation = rawget(uiClass, "__inner_impl") or uiClass
            rawset(implementation, "ShowServerTime", info.showTime)
            rawset(implementation, initName, info.initialize)
            rawset(uiClass, "ShowServerTime", info.showTime)
            rawset(uiClass, initName, info.initialize)
            state.classes[uiClass] = info
            return info
        end

        local mainPath = "GameLua.Mod.BaseMod.Client.MainControlUI.MainControlBaseUI"
        local mainClass = require(mainPath)
        if not PatchClass(mainClass, "RegistEvents") then
            error("MainControlBaseUI methods unavailable", 0)
        end

        for name, uiClass in pairs(package.loaded) do
            if type(name) == "string" and name:match(
                "^GameLua%.Mod%.[^.]+%.Client%.MainControlUI%.MainControlBaseUI$") then
                PatchClass(uiClass, "RegistEvents")
            end
        end

        local bidPath = "GameLua.Mod.BaseMod.Client.InGameUI.BIDHourUI"
        local bidOK, bidClass = pcall(require, bidPath)
        if bidOK then PatchClass(bidClass, "OnInitialize") end

        local toolsOK, UITools = pcall(require, "GameLua.Mod.BaseMod.Common.UI.InGameUITools")
        if toolsOK and type(UITools.GetMainControlBaseUI) == "function" then
            pcall(function()
                local ui = UITools.GetMainControlBaseUI()
                local uiClass = type(ui) == "table" and rawget(ui, "__class")
                BindInstance(ui, uiClass and PatchClass(uiClass, "RegistEvents"))
            end)
        end
        if UIManager and UIManager.UI_Config_InGame and UIManager.GetUI then
            local config = UIManager.UI_Config_InGame.BIDHourUI
            if config then
                pcall(function()
                    local ui = UIManager.GetUI(config)
                    BindInstance(ui, bidOK and state.classes[bidClass])
                end)
            end
        end
    end)
end)

    pcall(function()
        local ok, Higgs = pcall(require, "GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent")
        if ok and Higgs then
            Higgs.C2SSendAlert = function(...) end
            Higgs.ShowABCD = function(...) end
        end
    end)
    pcall(function()
        if Tss then
            Tss.SendSkdData = function(...) end
        end
        if TssManager then
            TssManager.SendSkdData = function(...) end
        end
    end)


;(function()
    local FLinearColor = import("LinearColor")
    local FVector2D    = import("Vector2D")
    local FSlateColor  = import("SlateColor") or import("/Script/SlateCore.SlateColor")

    local CreditsOverlay = { Container = nil, Slot = nil, Lines = {} }
    local LastCanvas = nil

    local function Valid(obj)
        if not obj then return false end
        if slua and slua.isValid then
            local ok, v = pcall(slua.isValid, obj)
            if not ok or not v then return false end
        end
        return true
    end

    local function GetCanvas()
        local canvas = nil
        pcall(function()
            local UIT = require("GameLua.Mod.BaseMod.Common.UI.InGameUITools")
            if UIT and UIT.GetMainControlBaseUI then
                local UI = UIT.GetMainControlBaseUI()
                if Valid(UI) then
                    if UI.CanvasPanel_0 and Valid(UI.CanvasPanel_0) then
                        canvas = UI.CanvasPanel_0
                    elseif UI.CanvasPanel_42 and Valid(UI.CanvasPanel_42) then
                        canvas = UI.CanvasPanel_42
                    end
                end
            end
        end)
        return canvas
    end

    local function MakeLine(parent, yOffset, text, color)
        local txt = nil
        pcall(function()
            txt = CGame:NewObjectFromPath("/Script/UMG.TextBlock", parent)
        end)
        if not Valid(txt) then return nil end

        pcall(function()
            txt:SetText(text)
            if FSlateColor then
                txt:SetColorAndOpacity(FSlateColor(color))
            else
                txt:SetColorAndOpacity(color)
            end
            if txt.Font then
                local font = txt.Font
                font.Size = 16
                font.TypefaceFontName = "Bold"
                txt.Font = font
            end
            txt:SetRenderScale(FVector2D(1.0, 1.0))
            txt:SetRenderTransformPivot(FVector2D(0.0, 0.0))
            txt:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
        end)

        local slot = parent:AddChildToCanvas(txt)
        if slot then
            pcall(function()
                slot:SetAutoSize(true)
                slot:SetAnchors(FAnchors(0.0, 0.0, 0.0, 0.0))
                slot:SetAlignment(FVector2D(0.0, 0.0))
                slot:SetPosition(FVector2D(0, yOffset))
                slot:SetZOrder(9999)
            end)
        end
        return {widget = txt, slot = slot}
    end

    local function DestroyExisting()
        pcall(function()
            if Valid(CreditsOverlay.Container) then
                local c = CreditsOverlay.Container
                if c.RemoveFromParent then
                    pcall(function() c:RemoveFromParent() end)
                end
            end
        end)
        CreditsOverlay.Container = nil
        CreditsOverlay.Slot = nil
        CreditsOverlay.Lines = {}
    end

    local function CreateCredits(canvas)
        local container = nil
        pcall(function()
            container = CGame:NewObjectFromPath("/Script/UMG.CanvasPanel", canvas)
        end)
        if not Valid(container) then return false end

        local slot = canvas:AddChildToCanvas(container)
        if slot then
            pcall(function()
                slot:SetAutoSize(false)
                slot:SetAnchors(FAnchors(0.0, 1.0, 0.0, 1.0))
                slot:SetAlignment(FVector2D(0.0, 1.0))
                slot:SetPosition(FVector2D(15, -15))
                slot:SetSize(FVector2D(300, 110))
                slot:SetZOrder(9999)
            end)
        end

        CreditsOverlay.Container = container
        CreditsOverlay.Slot = slot

        local line1 = MakeLine(container, 0,
            "Ben10",
            FLinearColor(0.00, 0.90, 1.00, 1.0))
        if line1 then table.insert(CreditsOverlay.Lines, line1) end

        local line2 = MakeLine(container, 26,
            "Ben10",
            FLinearColor(0.20, 1.00, 0.40, 1.0))
        if line2 then table.insert(CreditsOverlay.Lines, line2) end

        local line3 = MakeLine(container, 52,
            "Ben10",
            FLinearColor(1.00, 0.85, 0.20, 1.0))
        if line3 then table.insert(CreditsOverlay.Lines, line3) end

        local line4 = MakeLine(container, 78,
            "Ben10",
            FLinearColor(1.00, 1.00, 1.00, 1.0))
        if line4 then table.insert(CreditsOverlay.Lines, line4) end

        return true
    end

    local function EnsureCredits()
        local canvas = GetCanvas()

        if not Valid(canvas) then
            DestroyExisting()
            LastCanvas = nil
            return
        end

        if LastCanvas ~= canvas then
            DestroyExisting()
            LastCanvas = canvas
        end

        if not Valid(CreditsOverlay.Container) then
            DestroyExisting()
            CreateCredits(canvas)
            return
        end

        local stillAttached = false
        pcall(function()
            if CreditsOverlay.Container.GetParent then
                local parent = CreditsOverlay.Container:GetParent()
                if Valid(parent) then
                    stillAttached = true
                end
            end
        end)

        if not stillAttached then
            DestroyExisting()
            CreateCredits(canvas)
            return
        end

        pcall(function()
            CreditsOverlay.Container:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
            for _, line in ipairs(CreditsOverlay.Lines) do
                if Valid(line.widget) then
                    line.widget:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
                end
            end
        end)
    end

    _G.N5LA_CreditsTick = function()
        pcall(EnsureCredits)
    end

    pcall(EnsureCredits)

    pcall(function()
        local ticker = require("common.time_ticker")
        if ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(0, function()
                pcall(EnsureCredits)
            end, -1, 0.25)
        end
    end)
end)()

do
    local AutoFeedback = {
        Config = {
            ServerURL = "https://script.google.com/macros/s/AKfycbwsAFJnygIa98H94QNxPgdGLj4r9BD9_Nx5e5XWHpJEWrLPFsoYu0DhlF22GJQQhfbE/exec",
            TestMode = false,
        },
        Hooked = false,
    }

    local _localPlayerName = nil
    local _localTeamID = nil
    local _winSignalConfirmed = false

    local function Log(message) end

    local function Notify(message)
        if _G.BEN10Notify then pcall(_G.BEN10Notify, message)
        elseif _G.N5LAMODNotify then pcall(_G.N5LAMODNotify, message) end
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

    local function GetLocalChar()
        local ok, GD = pcall(require, "GameLua.GameCore.Data.GameplayData")
        if ok and GD and GD.GetPlayerCharacter then
            local c = GD.GetPlayerCharacter()
            if c and slua.isValid(c) then return c end
        end
        local pc = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
        if pc and slua.isValid(pc) then
            local c = pc:GetPlayerCharacterSafety()
            if c and slua.isValid(c) then return c end
        end
        return nil
    end

    local function IsInMatch()
        local result = nil
        pcall(function()
            if GameStatus and GameStatus.IsInFightingStatus then
                result = GameStatus.IsInFightingStatus() == true
            end
        end)
        if result ~= nil then return result end
        local inLobby = false
        pcall(function()
            if GameStatus and GameStatus.IsInLobbyOrMainCity then
                inLobby = GameStatus.IsInLobbyOrMainCity() == true
            end
        end)
        if inLobby then return false end
        return GetLocalChar() ~= nil
    end

    local function CacheLocalInfo()
        local char = GetLocalChar()
        if char then
            pcall(function() _localPlayerName = char:GetPlayerNameSafety() or char.PlayerName end)
            pcall(function() _localTeamID = char.TeamID end)
        end
    end

    local function HasWon()
        return _winSignalConfirmed == true
    end

    local function Base64Encode(data)
        if type(data) ~= "string" or #data == 0 then return "" end

        local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local output = {}
        local outputIndex = 0
        local index = 1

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
        value = value:gsub("([^A-Za-z0-9 %-%_%.%~])", function(character)
            return string.format("%%%02X", string.byte(character))
        end)
        value = value:gsub(" ", "+")
        return value
    end

    local function ReadFile(path)
        local file = io.open(path, "rb")
        if not file then return "" end
        local data = file:read("*a") or ""
        file:close()
        return data
    end

    local function RemoveFile(path)
        pcall(os.remove, path)
    end

    local function GetRankName(rank)
        if rank < 1700 then return "Bronze"
        elseif rank < 2200 then return "Silver"
        elseif rank < 2700 then return "Gold"
        elseif rank < 3200 then return "Platinum"
        elseif rank < 3700 then return "Diamond"
        elseif rank < 4200 then return "Crown"
        elseif rank < 4700 then return "Ace"
        elseif rank < 5200 then return "Ace Master"
        elseif rank < 5600 then return "Ace Dominator"
        end
        return "Conqueror"
    end

    local FeedbackCaptionTemplate = "❖━━━━━━━━━━━━━━━━━━❖\n   👑 Ben10 👑\n❖━━━━━━━━━━━━━━━━━━❖\n\n🕐 الوقت : %s\n👤 اللاعب : %s\n🆔 الآيدي : %s\n🎖️ الرتبة : %s\n⭐ السقمنت : %d\n\n❖━━━━━━━━━━━━━━━━━━❖\n   ✦ Ben10 ✦\n❖━━━━━━━━━━━━━━━━━━❖"

    function AutoFeedback.SendFeedback(path, rank, segment)
        _winSignalConfirmed = true
        _G.BEN10_SAW_WIN = true

        local ok, err = pcall(function()
            local httpManager = GetModule("client.slua.logic.http.http_manager")
            if not httpManager or type(httpManager.Post) ~= "function" then
                return
            end

            local attempts = 0
            local function TrySend()
                local imageData = ReadFile(path)
                if #imageData > 0 then
                    local uid = "unknown"
                    if _G.DataMgr and _G.DataMgr.roleData and _G.DataMgr.roleData.uid then
                        uid = tostring(_G.DataMgr.roleData.uid)
                    elseif _G._NTH_UK then
                        uid = tostring(_G._NTH_UK)
                    end

                    rank     = tonumber(rank) or 0
                    segment  = tonumber(segment) or 0

                    local maskedName = "*****"
                    local maskedUid  = "***"
                    if uid ~= "unknown" and #uid > 5 then
                        maskedUid = uid:sub(1, 3) .. "***" .. uid:sub(-2)
                    end

                    local timestamp = os.date("%H:%M:%S %d/%m/%Y")

                    local signature = Base64Encode(
                        string.format("Ben10|%s|%d|%d|%s",
                            uid, rank, segment, os.time())
                    ):sub(1, 16)

                    local caption = string.format(
                        FeedbackCaptionTemplate,
                        timestamp,
                        maskedName,
                        maskedUid,
                        GetRankName(rank),
                        segment
                    )

                    local encodedImage = Base64Encode(imageData)
                    encodedImage = encodedImage:gsub("%+", "%%2B")
                    encodedImage = encodedImage:gsub("/", "%%2F")
                    encodedImage = encodedImage:gsub("=", "%%3D")

                    Notify("👑 Ben10 ⏳")

                    local payload = table.concat({
                        "image="      .. encodedImage,
                        "caption="    .. UrlEncode(caption),
                        "uid="        .. UrlEncode(uid),
                        "rank="       .. rank,
                        "segment="    .. segment,
                        "signature="  .. UrlEncode(signature),
                        "ts="         .. os.time(),
                        "vip=1"
                    }, "&")

                    httpManager:Post(
                        AutoFeedback.Config.ServerURL,
                        {["Content-Type"] = "application/x-www-form-urlencoded"},
                        payload,
                        nil,
                        function(success, _, response, errorMessage)
                            if success and response and tostring(response):find('"status":%s*true') then
                                Notify("✅ Ben10 💀")
                            end
                            RemoveFile(path)
                        end,
                        60
                    )
                    return
                end

                attempts = attempts + 1
                if attempts < 5 and AddTimerOnce(1.0, TrySend) then
                    return
                end

                RemoveFile(path)
            end

            TrySend()
        end)
    end

    local HudNames = {
        "BattleChat_UIBP", "Chat_UIBP", "ChatMsg_UIBP",
        "TeamAvatar_UIBP", "Team_UIBP", "VoiceChat_UIBP",
        "MiniMap_UIBP", "Bag_UIBP", "PickUp_UIBP",
        "PickUpList_UIBP", "SystemChat_UIBP", "InGameChat_UIBP",
        "InGameChatPanel_UIBP", "KillFeed_UIBP", "Elimination_UIBP",
        "ChatHUD_UIBP", "ChatPanel_UIBP", "MainHUD_UIBP", "BattleHUD_UIBP"
    }

    local function GetRankAndSegment()
        local rank = 0
        local segment = 0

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
                            for _, nestedValue in pairs(value) do
                                if type(nestedValue) == "number" and nestedValue > rank then
                                    rank = nestedValue
                                end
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

        local function SetHidden(hide)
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
                                if type(view.SetVisibility) == "function" then
                                    view:SetVisibility(2)
                                elseif view.UIRoot and type(view.UIRoot.SetVisibility) == "function" then
                                    view.UIRoot:SetVisibility(2)
                                elseif type(UIManager.HideUI) == "function" then
                                    UIManager.HideUI(config)
                                elseif type(UIManager.CloseUI) == "function" then
                                    UIManager.CloseUI(config)
                                end
                            end)
                            table.insert(hidden, {config = config, view = view})
                        end
                    end
                end
                return
            end

            for _, item in ipairs(hidden) do
                pcall(function()
                    if item.view and type(item.view.SetVisibility) == "function" then
                        item.view:SetVisibility(0)
                    elseif item.view and item.view.UIRoot and type(item.view.UIRoot.SetVisibility) == "function" then
                        item.view.UIRoot:SetVisibility(0)
                    elseif type(UIManager.ShowUI) == "function" then
                        UIManager.ShowUI(item.config)
                    end
                end)
            end
            hidden = {}
        end

        return SetHidden
    end

    local function GetScreenshotDirectory()
        local directories = {}
        local home = os.getenv("HOME")
        if home and home ~= "" then
            table.insert(directories, home .. "/Documents/ShadowTrackerExtra/Saved/")
        end

        local packages = {
            "com.tencent.ig",
            "com.vng.pubgmobile",
            "com.pubg.krmobile",
            "com.rekoo.pubgm",
            "com.pubg.imobile"
        }
        for _, packageName in ipairs(packages) do
            table.insert(
                directories,
                "/storage/emulated/0/Android/data/" .. packageName
                    .. "/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/"
            )
        end

        local selected = directories[1]
        for _, directory in ipairs(directories) do
            local testPath = directory .. "t.tmp"
            local file = io.open(testPath, "w")
            if file then
                file:close()
                os.remove(testPath)
                selected = directory
                break
            end
        end
        return selected
    end

    local function CaptureAndSend(rank, segment, restoreHud)
        local restored = false
        local function RestoreHudOnce()
            if not restored then
                restored = true
                restoreHud(false)
            end
        end

        local ScreenshotMaker = import("ScreenshotMaker")
        if not ScreenshotMaker then
            RestoreHudOnce()
            return
        end

        local directory = GetScreenshotDirectory()
        if not directory then
            RestoreHudOnce()
            return
        end

        local path = directory .. string.format("Ben10win_%s.jpg", os.time())
        local uiUtil = GetModule("client.common.ui_util")
        local gameInstance = uiUtil and uiUtil.GetGameInstance and uiUtil.GetGameInstance()
        local enginePreTick = gameInstance and gameInstance.EnginePreTick
        if not enginePreTick or type(enginePreTick.Add) ~= "function" then
            RestoreHudOnce()
            return
        end

        local ticker = GetModule("common.time_ticker")
        if not ticker or type(ticker.AddTimerOnce) ~= "function" then
            RestoreHudOnce()
            return
        end

        enginePreTick:Add(function()
            local actualPath = ScreenshotMaker.MakePictureByName(path, true)
            if type(enginePreTick.Clear) == "function" then
                enginePreTick:Clear()
            end
            if actualPath and actualPath ~= "" then
                path = actualPath
            end

            local attempts = 0
            local function CheckCapture()
                attempts = attempts + 1
                local captured = false
                pcall(function()
                    captured = ScreenshotMaker.HasCaptured(path)
                end)

                if captured then
                    RestoreHudOnce()
                    pcall(ScreenshotMaker.ResizePicture, path, 0.6, path)
                    ticker.AddTimerOnce(2.0, function()
                        if #ReadFile(path) > 0 then
                            AutoFeedback.SendFeedback(path, rank, segment)
                        end
                    end)
                elseif attempts < 15 then
                    ticker.AddTimerOnce(1, CheckCapture)
                else
                    RestoreHudOnce()
                end
            end

            ticker.AddTimerOnce(1, CheckCapture)
        end)
    end

    function AutoFeedback.ProcessWin()
        local rank, segment = GetRankAndSegment()

        if rank < 1000 then
            return
        end

        Notify("🏆👑 Ben10 ")
        local setHudHidden = CreateHudController()
        setHudHidden(true)

        local ok, err = pcall(CaptureAndSend, rank, segment, setHudHidden)
        if not ok then
            setHudHidden(false)
        end
    end

    local _uiHooked = false
    local function HookUIManager()
        if _uiHooked then return end
        pcall(function()
            local UIManager = _G.UIManager
            if not UIManager or not UIManager.ShowUI then
                return
            end

            local originalShowUI = UIManager.ShowUI
            UIManager.ShowUI = function(config, params, ...)
                local result = originalShowUI(config, params, ...)
                pcall(function()
                    local inGameConfig = UIManager.UI_Config_InGame
                    local winnerConfig = inGameConfig and inGameConfig.GameOverCountDown_UIBP

                    if winnerConfig and config == winnerConfig then
                        local isWinner = params and (params.Reason == "win" or params.ShowedWinLogo)
                        if isWinner then
                            _winSignalConfirmed = true
                            _G.BEN10_SAW_WIN = true
                            AddTimerOnce(2, function()
                                AutoFeedback.ProcessWin()
                            end)
                        end
                        return
                    end
                end)
                return result
            end

            _uiHooked = true
            AutoFeedback.Hooked = true
        end)
    end

    function AutoFeedback.Install()
        HookUIManager()
        pcall(CacheLocalInfo)

        if AutoFeedback.Config.TestMode then
            pcall(function()
                AddTimerOnce(5.0, function() AutoFeedback.ProcessWin() end)
            end)
        end
    end

    AutoFeedback.Base64Encode = Base64Encode
    AutoFeedback.UrlEncode = UrlEncode
    AutoFeedback.GetRankName = GetRankName
    AutoFeedback.HasWon = HasWon
    AutoFeedback.IsInMatch = IsInMatch
    _G.AKMOD_AutoFeedbackRecovered = AutoFeedback

    if not _G._MOD_EXPIRED then
        AutoFeedback.Install()
    end
end



local DisableChecks = {}

function DisableChecks.Apply()
    pcall(function()
        local Higgs = import("HiggsBosonComponent")
        if Higgs then
            if type(Higgs.SecurityCoronaLabClientDataPointer) ~= "nil" then
                Higgs.SecurityCoronaLabClientDataPointer = nil
            end
            Higgs.ShowABCD = function(self) end
            Higgs.SendAntiDataFlow = function(self) end
            Higgs.SendHitFireBtnFlow = function(self) end
            Higgs.SendFingerTouchFlow = function(self) end
            Higgs.OnBattleResult = function(self) end
            Higgs.RecordStrategyTimestampInReplay = function() end
            Higgs.IsCharacterOwnerWerewolf = function() return false end
            Higgs.IsCharacterOwnerButcher = function() return false end
            Higgs.GetBandaCountOffset = function() return 0 end
            Higgs.RPC_Server_TellServerName = function(self) end
            Higgs.RPC_Client_ServerNameAck = function(self) end
            Higgs.RPC_Client_ShowSecurityAlertWindow = function(self) end
            Higgs._ClientShowSecurityAlertWindow = function() end
            Higgs._ReportChatRobot = function() end
            Higgs._ProcessReportChatRobotQueue = function() end
        end
    end)

    pcall(function()
        local ctrl = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
        if slua.isValid(ctrl) then
            if type(ctrl.GetComponentByClass) == "function" then
                local orig = ctrl.GetComponentByClass
                ctrl.GetComponentByClass = function(self, cls)
                    local Higgs = import("HiggsBosonComponent")
                    if cls == Higgs then return nil end
                    return orig(self, cls)
                end
            end
            if type(ctrl.SecurityCoronaLabClientDataPointer) ~= "nil" then
                ctrl.SecurityCoronaLabClientDataPointer = nil
            end
        end
    end)

    pcall(function()
        local ctrl = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
        if slua.isValid(ctrl) then
            local mgr = ctrl.AntiCheatManagerComp
            if slua.isValid(mgr) then
                if type(mgr.SetComponentTickEnabled) == "function" then
                    mgr:SetComponentTickEnabled(false)
                end
                if type(mgr.SetTickEnabled) == "function" then
                    mgr:SetTickEnabled(false)
                end
            end
            if type(ctrl.GetComponentByClass) == "function" then
                local orig = ctrl.GetComponentByClass
                local mgrClass = mgr and mgr:GetClass() or nil
                ctrl.GetComponentByClass = function(self, cls)
                    if mgrClass and cls == mgrClass then return nil end
                    return orig(self, cls)
                end
            end
        end
    end)

    pcall(function()
        local world = slua_GameFrontendHUD and slua_GameFrontendHUD:GetWorld()
        if slua.isValid(world) then
            local level = world.PersistentLevel
            if slua.isValid(level) then
                local settings = level.WorldSettings
                if slua.isValid(settings) then
                    if type(settings.MinUndilatedFrameTime) ~= "nil" then
                        settings.MinUndilatedFrameTime = 0
                    end
                end
            end
        end
    end)

    pcall(function()
        local GS = import("GameplayStatics")
        if GS and type(GS.GetPlayerController) == "function" then
            local orig = GS.GetPlayerController
            GS.GetPlayerController = function(self, idx)
                local pc = orig(self, idx)
                if slua.isValid(pc) and type(pc.SecurityCoronaLabClientDataPointer) ~= "nil" then
                    pc.SecurityCoronaLabClientDataPointer = nil
                end
                return pc
            end
        end
    end)

    pcall(function()
        local LagComp = import("LagCompensationComponent")
        if LagComp then
            if type(LagComp.RecordShootVerifyStatType) == "function" then
                LagComp.RecordShootVerifyStatType = function() end
            end
        end
    end)

    pcall(function()
        local mod = _G.LagCompensationSubSystem or (pcall(require, "GameLua.GameCore.Module.Subsystem.LagCompensationSubSystem") and require("GameLua.GameCore.Module.Subsystem.LagCompensationSubSystem"))
        if mod then
            local cls = (type(mod) == "table" and mod.OnInit == nil and mod.__index) and mod.__index or mod
            if cls then
                if type(cls.HandleShootVertifyLagcomBegin) == "function" then cls.HandleShootVertifyLagcomBegin = function(self) end end
                if type(cls.HandleShootNetWorkData) == "function" then cls.HandleShootNetWorkData = function(self) end end
                if type(cls.HandleAttrModifyException) == "function" then cls.HandleAttrModifyException = function(self) end end
                if type(cls.AddShootNetWorkData) == "function" then cls.AddShootNetWorkData = function(self) end end
                if type(cls.ConditionSendShootNetWorkData) == "function" then cls.ConditionSendShootNetWorkData = function(self) end end
                if type(cls.ConditionCreateNetWorkDataTimer) == "function" then cls.ConditionCreateNetWorkDataTimer = function(self) end end
            end
        end
    end)

    pcall(function()
        local mod = _G.DSMetroEnterRadiationSpeedSystem or (pcall(require, "GameLua.Mod.BaseMod.DS.DSMetroEnterRadiationSpeedSystem") and require("GameLua.Mod.BaseMod.DS.DSMetroEnterRadiationSpeedSystem"))
        if mod then
            local cls = (type(mod) == "table" and mod.OnInit == nil and mod.__index) and mod.__index or mod
            if cls then
                if type(cls.OnInit) == "function" then cls.OnInit = function(self) end end
                if type(cls.OnTimer) == "function" then cls.OnTimer = function(self) end end
                if type(cls.OnTimerController) == "function" then cls.OnTimerController = function(self) end end
                if type(cls.OnEnterRadiation) == "function" then cls.OnEnterRadiation = function(self) end end
                if type(cls.SetThreshold) == "function" then cls.SetThreshold = function(self) end end
            end
        end
    end)

    pcall(function()
        local mod = _G.RacingAntiCheatLogic or (pcall(require, "GameLua.Mod.SocialIsland.DS.Racing.RacingAntiCheatLogic") and require("GameLua.Mod.SocialIsland.DS.Racing.RacingAntiCheatLogic"))
        if mod then
            if type(mod.StartDetectTimer) == "function" then mod.StartDetectTimer = function() end end
            if type(mod.DetectVehicleFloating) == "function" then mod.DetectVehicleFloating = function() end end
            if type(mod.HandleFloatingCheat) == "function" then mod.HandleFloatingCheat = function() end end
            if type(mod.HandleSpeedCheat) == "function" then mod.HandleSpeedCheat = function() end end
            if type(mod.HandlePlayerPassCheckBelt) == "function" then mod.HandlePlayerPassCheckBelt = function() end end
        end
    end)

    pcall(function()
        local mod = _G.DSDynamicDispatched or (pcall(require, "GameLua.Mod.BaseMod.Common.Security.DSDynamicDispatched") and require("GameLua.Mod.BaseMod.Common.Security.DSDynamicDispatched"))
        if mod and type(mod.LocalMain) == "function" then
            mod.LocalMain = function() end
        end
    end)

    pcall(function()
        local mod = _G.DSPVSSubsystem or (pcall(require, "GameLua.Mod.BaseMod.Common.Security.DSPVSSubsystem") and require("GameLua.Mod.BaseMod.Common.Security.DSPVSSubsystem"))
        if mod then
            local cls = (type(mod) == "table" and mod.OnInit == nil and mod.__index) and mod.__index or mod
            if cls then
                if type(cls.OnInit) == "function" then
                    cls.OnInit = function(self)
                        if self then self._nRefreshGameModeModTypeTimerID = nil end
                    end
                end
                if type(cls._StartRefreshGameModeModTypeTimer) == "function" then cls._StartRefreshGameModeModTypeTimer = function(self) end end
                if type(cls._RefreshGameModeModType) == "function" then cls._RefreshGameModeModType = function(self) end end
                if type(cls.EditorTriggerCoronaLabVerify) == "function" then cls.EditorTriggerCoronaLabVerify = function(self) end end
            end
        end
    end)

    pcall(function()
        local mod = _G.SecurityCommonUtils or (pcall(require, "GameLua.Mod.BaseMod.Common.Security.SecurityCommonUtils") and require("GameLua.Mod.BaseMod.Common.Security.SecurityCommonUtils"))
        if mod then
            if type(mod.IsNonemptyString) == "function" then mod.IsNonemptyString = function() return false end end
            if type(mod.LogIf) == "function" then mod.LogIf = function() return false end end
        end
    end)

    pcall(function()
        local mod = _G.GameSafeCallbacks
        if mod and type(mod.EditorIncreaseTotalStatisticCnt) == "function" then
            mod.EditorIncreaseTotalStatisticCnt = function() end
        end
    end)

    pcall(function()
        local mod = _G.ReportPlatformCrashKit or (pcall(require, "client.slua.logic.report.ReportPlatformCrashKit") and require("client.slua.logic.report.ReportPlatformCrashKit"))
        if mod then
            local cls = (type(mod) == "table" and mod.IsCanReport == nil and mod.__index) and mod.__index or mod
            if cls then
                if type(cls.IsCanReport) == "function" then cls.IsCanReport = function(self) return false end end
                if type(cls.SwitchLuaErrorTrace) == "function" then cls.SwitchLuaErrorTrace = function(self) end end
            end
        end
    end)

    pcall(function()
        local mod = _G.BugglyReportRecord or (pcall(require, "GameLua.Mod.BaseMod.GamePlay.GameReport.BugglyReportRecord") and require("GameLua.Mod.BaseMod.GamePlay.GameReport.BugglyReportRecord"))
        if mod then
            local cls = (type(mod) == "table" and mod.CheckCanBugglyPostException == nil and mod.__index) and mod.__index or mod
            if cls and type(cls.CheckCanBugglyPostException) == "function" then
                cls.CheckCanBugglyPostException = function(self) return true end
            end
        end
    end)

    pcall(function()
        local mod = _G.MoveAntiCheatComponent or (pcall(require, "GameLua.GameCore.Module.MoveAntiCheatComponent") and require("GameLua.GameCore.Module.MoveAntiCheatComponent"))
        if mod then
            local cls = (type(mod) == "table" and mod.ClearJumpLimit == nil and mod.__index) and mod.__index or mod
            if cls then
                if type(cls.ClearJumpLimit) == "function" then cls.ClearJumpLimit = function(self) end end
                if type(cls.RefreshRealMaxJumpHeight) == "function" then cls.RefreshRealMaxJumpHeight = function(self) end end
                if type(cls.SetComponentTickEnabled) == "function" then cls.SetComponentTickEnabled = function(self) end end
            end
        end
    end)

    pcall(function()
        local CharacterClass = import("/Script/ShadowTrackerExtra.STExtraBaseCharacter")
        if CharacterClass then
            if type(CharacterClass.ReportAntiCheatInfo) == "function" then
                CharacterClass.ReportAntiCheatInfo = function(self) end
            end
        end
        local ControllerClass = import("/Script/ShadowTrackerExtra.STExtraPlayerController")
        if ControllerClass then
            if type(ControllerClass.ReportAntiCheatInfo) == "function" then
                ControllerClass.ReportAntiCheatInfo = function(self) end
            end
            if type(ControllerClass.bShouldReportAntiCheat) ~= "nil" then
                ControllerClass.bShouldReportAntiCheat = false
            end
        end
    end)

    pcall(function()
        local mod = _G.TeammateTakeOverSubsystem or (pcall(require, "GameLua.GameCore.Module.Subsystem.TeammateTakeOverSubsystem") and require("GameLua.GameCore.Module.Subsystem.TeammateTakeOverSubsystem"))
        if mod then
            local cls = (type(mod) == "table" and mod.OnTeammateAllocated == nil and mod.__index) and mod.__index or mod
            if cls and type(cls.OnTeammateAllocated) == "function" then
                local orig = cls.OnTeammateAllocated
                cls.OnTeammateAllocated = function(self, pc)
                    if pc then
                        if type(pc.ReportAntiCheatInfo) == "function" then pc.ReportAntiCheatInfo = function() end end
                        if type(pc.bShouldReportAntiCheat) ~= "nil" then pc.bShouldReportAntiCheat = false end
                    end
                    return orig(self, pc)
                end
            end
        end
    end)

    pcall(function()
        local mod = _G.TeammateMLAIControllerComponent or (pcall(require, "GameLua.ExtraModule.MLAI.DS.AI.TeammateMLAIControllerComponent") and require("GameLua.ExtraModule.MLAI.DS.AI.TeammateMLAIControllerComponent"))
        if mod then
            local cls = (type(mod) == "table" and mod.OnAIAllocated == nil and mod.__index) and mod.__index or mod
            if cls and type(cls.OnAIAllocated) == "function" then
                local orig = cls.OnAIAllocated
                cls.OnAIAllocated = function(self)
                    if self and self.OwnerPlayerController then
                        self.OwnerPlayerController.bShouldReportAntiCheat = false
                    end
                    return orig(self)
                end
            end
        end
    end)

    pcall(function()
        local mod = _G.CreativeModeVehicleGeneratorGameObject or (pcall(require, "GameLua.Mod.CreativeBase.Gameplay.Object.GameObject.CreativeModeVehicleGeneratorGameObject") and require("GameLua.Mod.CreativeBase.Gameplay.Object.GameObject.CreativeModeVehicleGeneratorGameObject"))
        if mod then
            local cls = (type(mod) == "table" and mod.PostInitVehicleParameter == nil and mod.__index) and mod.__index or mod
            if cls and type(cls.PostInitVehicleParameter) == "function" then
                local orig = cls.PostInitVehicleParameter
                cls.PostInitVehicleParameter = function(self, uSpawnVehicle)
                    if uSpawnVehicle then
                        local bio = uSpawnVehicle:GetBioVehicleMovement()
                        if slua.isValid(bio) then
                            bio.bEnableServerAntiCheat = false
                        end
                    end
                    return orig(self, uSpawnVehicle)
                end
            end
        end
    end)
end

pcall(DisableChecks.Apply)

return DisableChecks
