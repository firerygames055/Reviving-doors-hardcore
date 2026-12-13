-- Reconstructed Standalone "Dear God" Entity Script for Roblox DOORS (Immediate Audio Stop)
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/DripCapybara/Test/main/Doors/Backup/Source.lua"))()
local CameraShaker = require(game.ReplicatedStorage.CameraShaker)
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

-- Prevent spawning during Seek chase or Door 50 (Figure)
if workspace:FindFirstChild("SeekMovingNewClone") or workspace.CurrentRooms:FindFirstChild("50") then
    return
end

getgenv().death = false

-- Load the ambient/chase sound from GitHub
local function GetGitSound(url, fileName)
    if writefile and (getcustomasset or getsynasset) then
        writefile(fileName .. ".mp3", game:HttpGet(url))
        local sound = Instance.new("Sound")
        sound.SoundId = (getcustomasset or getsynasset)(fileName .. ".mp3")
        return sound
    end
    -- Fallback if executor doesn't support custom assets
    local fallback = Instance.new("Sound")
    fallback.SoundId = "rbxassetid://9125713501"
    return fallback
end

local chaseSound = GetGitSound("https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/Followed.mp3", "followed")
chaseSound.Parent = workspace
chaseSound.Volume = 0
chaseSound.Looped = true

-- Setup Camera Shaker
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCFrame)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCFrame
end)
camShake:Start()

-- Create Entity
local entity = Spawner.createEntity({
    CustomName = "Deer God",
    Model = "12262883448",
    Speed = 25,
    DelayTime = 0,
    HeightOffset = 0,
    CanKill = true,
    KillRange = 40,
    BreakLights = true,
    FlickerLights = {
        true, -- Enabled
        40     -- Duration
    },
    Cycles = {
        Min = 1,
        Max = 1,
        WaitTime = 0
    },
    CamShake = {
        true,
        {5, 15, 0.1, 1},
        100
    },
    Jumpscare = {
            true,
            {
                Image1 = "rbxassetid://0",
                Image2 = "rbxassetid://0",
                Shake = true,
                Sound1 = {
                    "rbxassetid://0",
                    { Volume = 2 },
                },
                Sound2 = {
                    "rbxassetid://116282238939992",
                    { Volume = 3 },
                },
                Flashing = {
                    true,
                    Color3.fromRGB(37, 24, 88),
                },
                Tease = {
                    false,
                    Min = 1,
                    Max = 3,
                },
            },
    },
    CustomDialog = {
        "You died to who you call Dear God...",
        "Closets don't work so try hiding",
        "It's form is also incomprehensible to the human eye.",
        "So avoid eye contact"
    }
})

-- Entity Events
entity.Debug.OnEntitySpawned = function()
    chaseSound:Play()
    TweenService:Create(chaseSound, TweenInfo.new(3), { Volume = 0.7 }):Play()
    camShake:ShakeSustain(CameraShaker.Presets.Earthquake)
end

entity.Debug.OnEntityDespawned = function()
    camShake:StopSustained(5)
    
    -- Immediately stop and remove the chase sound
    chaseSound:Stop()
    chaseSound:Destroy()

    -- Trigger Custom Achievement if player survived
    if getgenv().death == false then
        local Achievements = require(Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.AchievementUnlock)
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        
        for _, v in pairs(require(ReplicatedStorage.Achievements)) do
            v.Title = "Last Chance To Look Away"
            v.Desc = "Why are you running?"
            v.Reason = "Survive the rare Entity called Dear God"
            v.BadgeId = 2129311966
            v.Category = 10
        end
        Achievements(nil, "Join")
    end
end

entity.Debug.OnDeath = function()
    getgenv().death = true
end

-- Run the entity
Spawner.runEntity(entity)
