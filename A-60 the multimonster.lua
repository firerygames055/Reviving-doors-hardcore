local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local CameraShaker = require(ReplicatedStorage:WaitForChild("CameraShaker"))

-- 1. Load Vynixu Entity Spawner V2
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/Focuslol666/Utilities/refs/heads/patch-1/Doors/Entity%20Spawner/V2/Source.lua"))()

-- 2. Load Custom Jumpscare Sound from GitHub
local function GetGitSoundID(url, fileName)
    local path = "customObject_Sound_" .. tostring(fileName) .. ".mp3"
    if not isfile(path) then
        writefile(path, game:HttpGet(url))
    end
    return (getcustomasset or getsynasset)(path)
end

local A60_JumpscareSound = GetGitSoundID(
    "https://github.com/Kotyara19k-Doorsspawner/Random-files/raw/refs/heads/main/A60JumpscareOld.mp3",
    "asixtyScareOmg"
)

-- 3. Achievement Unlocker Helper
local function UnlockA60Achievement()
    local Achievements = require(ReplicatedStorage.Achievements)
    local AchievementUnlock = require(LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.AchievementUnlock)

    local data = {
        Title = "A nostalgic fright...",
        Desc = "Might Come back...",
        Reason = "Encounter and survive the rare Entity called A-60",
        BadgeId = 2129311962,
        Category = 10
    }

    local oldJoin = Achievements.Join
    Achievements.Join = data
    AchievementUnlock(nil, "Join")
    Achievements.Join = oldJoin
end

-- 4. Main A-60 Spawn Function (V2 Format)
local function SpawnA60()
    -- Prevent spawning during Seek chase
    if workspace:FindFirstChild("SeekMovingNewClone") then
        return
    end

    local diedToEntity = false

    local entity = Spawner.Create({
        Entity = {
            Name = "A-60",
            Asset = "rbxassetid://12263106166",
            HeightOffset = 0.5
        },
        Lights = {
            Flicker = {
                Enabled = true,
                Duration = 2
            },
            Shatter = true,
            Repair = false
        },
        Earthquake = {
            Enabled = false
        },
        CameraShake = {
            Enabled = true,
            Range = 100,
            Values = {30, 30, 0.1, 1}
        },
        Movement = {
            Speed = 350,
            Delay = 3,
            Reversed = false
        },
        Rebounding = {
            Enabled = true,
            Type = "Ambush",
            Min = 3,
            Max = 5,
            Delay = 2
        },
        Damage = {
            Enabled = true,
            Range = 50,
            Amount = 125
        },
        Crucifixion = {
            Enabled = true,
            Range = 40,
            Resist = false,
            Break = true
        },
        Death = {
            Type = "Guiding",
            Hints = {
                "You died to an enitity designated as A-60",
                "It can appear at any moment, a loud scream will anounce its presence",
                "When you hear it spawn you must stay out of its reach as soon as possible",
                "It knows exactly where you are so hiding in different places will not work.."
            },
            Cause = "A-60"
        }
    })

    -- Custom Jumpscare & Death Tracking
    entity:SetCallback("OnDamagePlayer", function(newHealth)
        if newHealth <= 0 then
            diedToEntity = true

            -- Play A-60 Jumpscare Sound
            local scareSound = Instance.new("Sound")
            scareSound.SoundId = A60_JumpscareSound
            scareSound.Volume = 5
            scareSound.Parent = workspace
            scareSound:Play()
            Debris:AddItem(scareSound, 5)
        end
    end)

    -- Despawn Effects (Red Tint, Low-Pitch Roar, Camera Shake, Achievement)
    entity:SetCallback("OnDespawned", function()
        local despawnSound = Instance.new("Sound")
        despawnSound.SoundId = "rbxassetid://7757472223"
        despawnSound.Pitch = 0.1
        despawnSound.Volume = 10
        despawnSound.Parent = workspace
        despawnSound:Play()
        Debris:AddItem(despawnSound, 25)

        local colorEffect = Instance.new("ColorCorrectionEffect")
        colorEffect.Name = "A60_Despawn"
        colorEffect.TintColor = Color3.fromRGB(255, 0, 4)
        colorEffect.Saturation = -0.7
        colorEffect.Contrast = 0.2
        colorEffect.Parent = Lighting

        TweenService:Create(
            colorEffect,
            TweenInfo.new(20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { TintColor = Color3.fromRGB(255, 255, 255), Saturation = 0, Contrast = 0 }
        ):Play()
        Debris:AddItem(colorEffect, 24)

        TweenService:Create(
            despawnSound,
            TweenInfo.new(20),
            { Volume = 0 }
        ):Play()

        local shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
            Camera.CFrame = Camera.CFrame * shakeCf
        end)
        shaker:Start()
        shaker:ShakeOnce(5, 45, 0.1, 20, 2, 20)

        if not diedToEntity then
            pcall(UnlockA60Achievement)
        end
    end)

    entity:Run()
end

-- Run immediately for testing (or trigger via your main loop)
SpawnA60()
