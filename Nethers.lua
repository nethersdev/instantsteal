-- =============================================
--   INSTANT STEAL TP / E/R TELEPORT HELPER
--   sticky on top 
--   (Compact, Podium 1 / 10 only)
-- =============================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- --- COLORS ---
local FLASH_BLUE   = Color3.fromRGB(40, 80, 200)
local FLASH_PURPLE = Color3.fromRGB(120, 40, 180)
local BG_DARK      = Color3.fromRGB(20, 20, 20)
local GREY_MED     = Color3.fromRGB(60, 60, 60)
local GREY_LIGHT   = Color3.fromRGB(100, 100, 100)
local TEXT_WHITE   = Color3.fromRGB(255, 255, 255)

-- ----- SECOND SCRIPT GLOBALS & FUNCTIONS (YZK SEMI TP) -----

-- Cleanup previous instance
if _G.MergedSemiTPCleanup then pcall(_G.MergedSemiTPCleanup) end
_G.MergedSemiTPCleanup = function()
    if _G.MergedConnections then
        for _, conn in ipairs(_G.MergedConnections) do pcall(function() conn:Disconnect() end) end
        _G.MergedConnections = {}
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name:find("ESPBox_") or obj.Name:find("Cosmic") then
            pcall(function() obj:Destroy() end)
        end
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local g = pg:FindFirstChild("UGC_SemiTP")
        if g then pcall(function() g:Destroy() end) end
    end
    _G.MergedSemiTPActive = false
end
pcall(_G.MergedSemiTPCleanup)

local connections = {}
_G.MergedConnections = connections
_G.MergedSemiTPActive = true

-- ========== POSITIONS (from kalon) ==========
local pos1      = Vector3.new(-352.98, -7,    74.30)
local pos2      = Vector3.new(-352.98, -6.49, 45.76)
local standing1 = Vector3.new(-336.36, -4.59, 99.51)   -- will be Podium 10
local standing2 = Vector3.new(-334.81, -4.59, 18.90)   -- will be Podium 1

local spot1_sequence = {
    CFrame.new(-370.810913, -7.00000334, 41.2687263,  0.99984771,  1.22364419e-09,  0.0174523517, -6.54859778e-10, 1, -3.2596418e-08, -0.0174523517,  3.25800258e-08,  0.99984771),
    CFrame.new(-336.355286, -5.10107088, 17.2327671, -0.999883354, -2.76150569e-08,  0.0152716246, -2.88224964e-08, 1, -7.88441525e-08, -0.0152716246, -7.9275118e-08, -0.999883354)
}
local spot2_sequence = {
    CFrame.new(-354.782867, -7.00000334, 92.8209305, -0.999997616, -1.11891862e-09, -0.00218066527, -1.11958298e-09, 1, 3.03415071e-10, 0.00218066527, 3.05855785e-10, -0.999997616),
    CFrame.new(-336.942902, -5.10106993, 99.3276443,  0.999914348, -3.63984611e-08,  0.0130875716,  3.67094941e-08, 1, -2.35254749e-08, -0.0130875716,  2.40038975e-08,  0.999914348)
}

-- ========== HELPER FUNCTIONS ==========
local function getHRP()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
end

local function equipCarpet()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not backpack then return end
    local carpet = char:FindFirstChild("Flying Carpet") or backpack:FindFirstChild("Flying Carpet")
    if carpet then hum:EquipTool(carpet) end
end

-- ========== FFLAGS (Cxrsxd) ==========
local function applyFFlags()
    local flags = {
        {"GameNetPVHeaderRotationalVelocityZeroCutoffExponent", "-5000"},
        {"LargeReplicatorWrite5", "true"},
        {"LargeReplicatorEnabled9", "true"},
        {"AngularVelociryLimit", "360"},
        {"TimestepArbiterVelocityCriteriaThresholdTwoDt", "2147483646"},
        {"S2PhysicsSenderRate", "15000"},
        {"DisableDPIScale", "true"},
        {"MaxDataPacketPerSend", "2147483647"},
        {"ServerMaxBandwith", "52"},
        {"PhysicsSenderMaxBandwidthBps", "20000"},
        {"MaxTimestepMultiplierBuoyancy", "2147483647"},
        {"SimOwnedNOUCountThresholdMillionth", "2147483647"},
        {"MaxMissedWorldStepsRemembered", "-2147483648"},
        {"CheckPVDifferencesForInterpolationMinVelThresholdStudsPerSecHundredth", "1"},
        {"StreamJobNOUVolumeLengthCap", "2147483647"},
        {"DebugSendDistInSteps", "-2147483648"},
        {"MaxTimestepMultiplierAcceleration", "2147483647"},
        {"LargeReplicatorRead5", "true"},
        {"SimExplicitlyCappedTimestepMultiplier", "2147483646"},
        {"GameNetDontSendRedundantNumTimes", "1"},
        {"CheckPVLinearVelocityIntegrateVsDeltaPositionThresholdPercent", "1"},
        {"CheckPVCachedRotVelThresholdPercent", "10"},
        {"LargeReplicatorSerializeRead3", "true"},
        {"ReplicationFocusNouExtentsSizeCutoffForPauseStuds", "2147483647"},
        {"NextGenReplicatorEnabledWrite4", "true"},
        {"CheckPVDifferencesForInterpolationMinRotVelThresholdRadsPerSecHundredth", "1"},
        {"GameNetDontSendRedundantDeltaPositionMillionth", "1"},
        {"InterpolationFrameVelocityThresholdMillionth", "5"},
        {"StreamJobNOUVolumeCap", "2147483647"},
        {"InterpolationFrameRotVelocityThresholdMillionth", "5"},
        {"WorldStepMax", "30"},
        {"TimestepArbiterHumanoidLinearVelThreshold", "1"},
        {"InterpolationFramePositionThresholdMillionth", "5"},
        {"TimestepArbiterHumanoidTurningVelThreshold", "1"},
        {"MaxTimestepMultiplierContstraint", "2147483647"},
        {"GameNetPVHeaderLinearVelocityZeroCutoffExponent", "-5000"},
        {"CheckPVCachedVelThresholdPercent", "10"},
        {"TimestepArbiterOmegaThou", "1073741823"},
        {"MaxAcceptableUpdateDelay", "1"},
        {"LargeReplicatorSerializeWrite4", "true"},
    }
    for _, data in ipairs(flags) do
        pcall(function() if setfflag then setfflag(data[1], data[2]) end end)
    end
end

local function respawnPlayer()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Dead) end
        char:ClearAllChildren()
        local f = Instance.new("Model", workspace)
        LocalPlayer.Character = f
        task.wait()
        LocalPlayer.Character = char
        f:Destroy()
    end
end

-- ========== ANIMAL SCANNER (from second script) ==========
local allAnimalsCache    = {}
local PromptMemoryCache  = {}
local InternalStealCache = {}
local AUTO_STEAL_PROX_RADIUS = 200

local function isMyBase(plotName)
    local plot = workspace.Plots:FindFirstChild(plotName)
    if not plot then return false end
    local sign = plot:FindFirstChild("PlotSign")
    return sign and sign:FindFirstChild("YourBase") and sign.YourBase.Enabled
end

local function scanSinglePlot(plot)
    if not plot or not plot:IsA("Model") or isMyBase(plot.Name) then return end
    local podiums = plot:FindFirstChild("AnimalPodiums")
    if not podiums then return end
    for _, podium in ipairs(podiums:GetChildren()) do
        if podium:IsA("Model") and podium:FindFirstChild("Base") then
            table.insert(allAnimalsCache, {
                plot = plot.Name,
                slot = podium.Name,
                worldPosition = podium:GetPivot().Position,
                uid = plot.Name .. "_" 
