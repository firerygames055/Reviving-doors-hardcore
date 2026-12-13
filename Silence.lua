-- =========================================================================
-- COMPLETE STANDALONE SILENCE SCRIPT (Extracted from DOORS Hardcore)
-- Includes: Model, Slow Movement (Speed 40), Light Breaking, Jumpscare,
-- Guiding Light Death Hint, & "Eyes Closed Ears open" Achievement Unlock
-- =========================================================================

local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/DripCapybara/Test/main/Doors/Backup/Source.lua"))()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local achievementUnlocked = false
local playerDied = false

-- 1. Achievement Unlock Function ("Eyes Closed Ears open" - lines 1076-1097)
local function unlockSilenceAchievement()
    if achievementUnlocked then return end
    achievementUnlocked = true

    pcall(function()
        local AchievementUnlock = require(LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.AchievementUnlock)
        local AchievementsData = require(ReplicatedStorage.Achievements)

        if AchievementsData.Join then
            AchievementsData.Join.Title = "Eyes Closed Ears open"
            AchievementsData.Join.Desc = "Stay silent or I wont be heard"
            AchievementsData.Join.Reason = "Encounter Silence"
            AchievementsData.Join.BadgeId = 132736366212455
            AchievementsData.Join.Category = 10
        end

        AchievementUnlock(nil, "Join")
    end)
end

-- 2. Main Silence Spawn Function
local function spawnSilence()
    playerDied = false

    local entity = Spawner.createEntity({
        CustomName = "Silence",
        Model = "rbxassetid://12797525404", -- Alternate ID from /silence command: "rbxassetid://11535812658"
        Speed = 40,
        DelayTime = 0,
        HeightOffset = 0,
        CanKill = true,
        KillRange = 50,
        BackwardsMovement = false,
        BreakLights = true,
        FlickerLights = {
            false, -- No warning flicker; relies on faint audio & breaking lights as it passes
            1,
        },
        Cycles = {
            Min = 1,
            Max = 1,
            WaitTime = 0,
        },
        CamShake = {
            true,
            {2, 10, 0.1, 1}, -- Subtle shake so it remains hard to detect
            50,
        },
        Jumpscare = {
            true,
            {
                Image1 = "rbxassetid://11394027278",
                Image2 = "rbxassetid://11395249153",
                Shake = true,
                Sound1 = {
                    "rbxassetid://10483790459",
                    { Volume = 2 },
                },
                Sound2 = {
                    "rbxassetid://10483837590",
                    { Volume = 3 },
                },
                Flashing = {
                    true,
                    Color3.fromRGB(255, 255, 255),
                },
                Tease = {
                    true,
                    Min = 1,
                    Max = 3,
                },
            },
        },
        CustomDialog = {
            "You died to who you call Silence",
            "Stay as silent as possible when you suspect its coming, so you know when to hide!",
            "Its slow, but hard to hear",
            "so hide!",
        },
    })

    entity.Debug.OnDeath = function()
        playerDied = true
        pcall(function()
            ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = "Silence"
        end)
    end

    entity.Debug.OnEntityDespawned = function()
        if not playerDied then
            unlockSilenceAchievement()
        end
    end

    Spawner.runEntity(entity)
end

-- Execute immediately
spawnSilence()
