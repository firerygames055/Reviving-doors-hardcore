-- ============================================
-- A-60 独立实体脚本（修复版）
-- 提取自 Doors Hardcore 脚本
-- ============================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local humanoid = char:WaitForChild("Humanoid")

-- ========== A-60 配置 ==========
local A60_MODEL_ID      = "12263106166"          -- A-60 模型
local A60_SPEED         = 350                    -- 速度
local A60_DELAY         = 3                      -- 延迟
local A60_HEIGHT_OFFSET = 0.5                    -- 高度偏移
local A60_CAN_KILL      = false                  -- Hardcore 中为 false（只吓不死）
local SPAWN_INTERVAL    = 680                    -- 刷新间隔（秒）

-- 音效与图片
local A60_SCARE_SOUND_ID = "rbxassetid://7757472223"   -- 惊吓/消散音效
local A60_IMAGE_1        = "rbxassetid://11394048190"
local A60_IMAGE_2        = "rbxassetid://11395251069"

-- 成就
local A60_BADGE_ID   = 2129311962
local A60_TITLE      = "A nostalgic fright..."
local A60_DESC       = "Might Come back..."
local A60_REASON     = "Encounter and survive the rare Entity called A-60"
local A60_CATEGORY   = 10

-- ========== 音频下载与适配（修复部分） ==========
-- 原脚本的 updt / GetGitSoundID 在反混淆后已损坏
-- 这里用 writefile + getcustomasset/getsynasset 重建

local function loadCustomSound(fileName, url)
    -- 如果执行器不支持 writefile，直接返回 rbxassetid
    if not writefile then
        warn("[A-60] 执行器不支持 writefile，无法下载自定义音频")
        return A60_SCARE_SOUND_ID
    end

    local path = fileName .. ".mp3"

    -- 下载音频（如果文件不存在）
    if isfile and not isfile(path) then
        local ok, data = pcall(function()
            return game:HttpGet(url, true)
        end)
        if ok and data then
            writefile(path, data)
        else
            warn("[A-60] 音频下载失败: " .. url)
            return A60_SCARE_SOUND_ID
        end
    end

    -- 适配 getcustomasset（现代执行器）或 getsynasset（旧执行器）
    local assetId
    if getcustomasset then
        assetId = getcustomasset(path)
    elseif getsynasset then
        assetId = getsynasset(path)
    else
        warn("[A-60] 执行器不支持 getcustomasset/getsynasset")
        return A60_SCARE_SOUND_ID
    end

    return assetId
end

-- 下载 A-60 惊吓音效（来自 Hardcore 脚本的 GitHub 源）
-- 注意：原脚本的 URL 指向一个 mp3，这里保留原始地址
local A60_GITHUB_SOUND_URL = "https://github.com/Noonie1/goob/blob/main/A-60jumpscare%20(1).mp3?raw=true"
local A60_SCARE_ASSET = loadCustomSound("a60_scare", A60_GITHUB_SOUND_URL)

-- ========== 工具函数 ==========
local function seekActive()
    return workspace:FindFirstChild("SeekMovingNewClone") ~= nil
end

-- ========== 实体库加载 ==========
local EntityLib = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/DripCapybara/Test/main/Doors/Backup/Source.lua"
))()

-- ========== 成就解锁辅助 ==========
local AchievementUnlock = require(
    player.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.AchievementUnlock
)

local function unlockA60Achievement()
    getgenv().Title       = A60_TITLE
    getgenv().Description = A60_DESC
    getgenv().Reason      = A60_REASON
    getgenv().BadgeId     = A60_BADGE_ID
    getgenv().Category    = A60_CATEGORY
    AchievementUnlock(nil, "Join")
end

-- ========== 核心生成函数 ==========
local function spawnA60()
    if seekActive() then
        return
    end

    getgenv().a60Death = false

    local entity = EntityLib.createEntity({
        Model          = A60_MODEL_ID,
        Speed          = A60_SPEED,
        DelayTime      = A60_DELAY,
        HeightOffset   = A60_HEIGHT_OFFSET,
        CanKill        = A60_CAN_KILL,
        FlickerLights  = true,
        Cycles         = true,
        CamShake       = true,
        Jumpscare      = true,
        CustomDialog   = true,
    })

    -- 实体消散时的效果（完全还原 Hardcore 逻辑）
    entity.Debug.OnEntityDespawned = function()
        local snd = Instance.new("Sound")
        snd.SoundId = A60_SCARE_ASSET
        snd.Pitch = 0.1
        snd.Volume = 10
        snd.Parent = workspace
        snd:Play()
        game.Debris:AddItem(snd, 25)

        -- 红色色差淡出
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "A60_Despawn"
        cc.TintColor = Color3.fromRGB(255, 0, 4)
        cc.Saturation = -0.7
        cc.Contrast = 0.2
        game.Debris:AddItem(cc, 40)

        TweenService:Create(cc, TweenInfo.new(1), {
            TintColor = Color3.fromRGB(255, 255, 255),
            Saturation = 0,
            Contrast = 0,
        }):Play()

        TweenService:Create(snd, TweenInfo.new(1), { Volume = 0 }):Play()

        -- 镜头震动
        local CameraShaker = require(ReplicatedStorage.CameraShaker)
        local shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
            workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * cf
        end)
        shaker:Start()
        shaker:ShakeOnce(5, 45, 0.1, 20, 2, 20)

        -- 成就判定
        if getgenv().a60Death then
            unlockA60Achievement()
        end
    end

    entity.Debug.OnEntityStartMoving = function() end
    entity.Debug.OnDeath = function()
        getgenv().a60Death = true
    end

    EntityLib.runEntity(entity)

    -- 惊吓/ teaser 叠加层
    EntityLib.runEntity({
        Image1   = A60_IMAGE_1,
        Image2   = A60_IMAGE_2,
        Shake    = true,
        Sound1   = A60_SCARE_ASSET,
        Sound2   = A60_SCARE_ASSET,
        Flashing = true,
        Tease    = true,
    })
end

-- ========== 循环启动 ==========
task.spawn(function()
    while true do
        task.wait(SPAWN_INTERVAL)
        spawnA60()
    end
end)

print("[A-60] 独立脚本已加载，每 " .. SPAWN_INTERVAL .. " 秒尝试生成一次")
