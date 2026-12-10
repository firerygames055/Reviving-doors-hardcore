-- Standalone A-60 Spawner (Extracted & Reconstructed from DOORS Hardcore)
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/DripCapybara/Test/main/Doors/Backup/Source.lua"))()
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

-- 1. GitHub Audio Loader for A-60 Jumpscare ("asixtyScareOmg")
local function getGitSoundId(url, fileName)
    local path = fileName .. ".mp3"
    if not isfile(path) then
        local success, data = pcall(function()
            return game:HttpGet(url)
        end)
        if success and data then
            writefile(path, data)
        else
            warn("Failed to load A-60 jumpscare audio: " .. url)
            return "rbxassetid://7757472223" -- Fallback sound
        end
    end
    local assetFunc = getcustomasset or getsynasset
    return assetFunc and assetFunc(path) or "rbxassetid://7757472223"
end

local jumpscareSoundId = getGitSoundId(
    "https://github.com/firerygames055/Reviving-doors-hardcore/raw/refs/heads/main/132942725846535.mp3",
    "asixtyScareOmg"
)

local achievementUnlocked = false

-- 2. Main A-60 Spawn Function
local function spawnA60()
    local entity = Spawner.createEntity({
        CustomName = "A-60",
        Model = "rbxassetid://12263106166",
        Speed = 350,
        DelayTime = 3,
        HeightOffset = 0.5,
        CanKill = true,
        KillRange = 50,
        BackwardsMovement = false,
        BreakLights = true,
        FlickerLights = {
            true,
            1,
        },
        Cycles = {
            Min = 1,
            Max = 1,
            WaitTime = 0,
        },
        CamShake = {
            true,
            {5, 20, 0.1, 1},
            100,
        },
        Jumpscare = {
            true,
            {
                Image1 = "rbxassetid://104901398523249",
                Image2 = "rbxassetid://71073596235637",
                Shake = true,
                Sound1 = {
                    jumpscareSoundId,
                    { Volume = 5 },
                },
                Sound2 = {
                    jumpscareSoundId,
                    { Volume = 5 },
                },
                Flashing = {
                    true,
                    Color3.fromRGB(255, 0, 0),
                },
                Tease = {
                    true,
                    Min = 1,
                    Max = 3,
                },
            },
        },
        CustomDialog = {
            "You died to A-60...",
            "Pay attention to the static and hide quickly!",
        },
    })

    -- Original Hardcore Despawn Aftermath (Red Tint + Low Roar + Heavy Shake)
    entity.Debug.OnEntityDespawned = function()
        local despawnSound = Instance.new("Sound")
        despawnSound.SoundId = "rbxassetid://7757472223"
        despawnSound.Pitch = 0.1
        despawnSound.Volume = 10
        despawnSound.Parent = workspace
        despawnSound:Play()
        game.Debris:AddItem(despawnSound, 25)

        TweenService:Create(despawnSound, TweenInfo.new(20), { Volume = 0 }):Play()

        local cc = Instance.new("ColorCorrectionEffect", game.Lighting)
        cc.Name = "A60Despawn"
        cc.TintColor = Color3.fromRGB(255, 0, 4)
        cc.Saturation = -0.7
        cc.Contrast = 0.2
        game.Debris:AddItem(cc, 40)

        TweenService:Create(cc, TweenInfo.new(40), {
            TintColor = Color3.fromRGB(255, 255, 255),
            Saturation = 0,
            Contrast = 0,
        }):Play()

        camShake:ShakeOnce(5, 45, 0.1, 20, 2, 20)

        if not achievementUnlocked then
            achievementUnlocked = true
            -- Original Hardcore Achievement Data:
            -- Title: "A nostalgic fright..."
            -- Description: "Might Come back..."
            -- Reason: "Encounter and survive the rare Entity called A-60"
            -- BadgeId: 110592293391287
        end
    end

    Spawner.runEntity(entity)
end

-- Execute immediately
spawnA60()
