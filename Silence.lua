local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer

-- 1. Load Vynixu Entity Spawner V2
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/Focuslol666/Utilities/refs/heads/patch-1/Doors/Entity%20Spawner/V2/Source.lua"))()

-- 2. Custom Silence Jumpscare UI (Recreates V1 Jumpscare)
local function TriggerSilenceJumpscare()
    local gui = Instance.new("ScreenGui")
    gui.Name = "SilenceJumpscare"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bg.BorderSizePixel = 0
    bg.Parent = gui

    local face = Instance.new("ImageLabel")
    face.AnchorPoint = Vector2.new(0.5, 0.5)
    face.Position = UDim2.new(0.5, 0, 0.5, 0)
    face.Size = UDim2.new(0.5, 0, 0.7, 0)
    face.SizeConstraint = Enum.SizeConstraint.RelativeYY
    face.BackgroundTransparency = 1
    face.Image = "rbxassetid://11394027278"
    face.Parent = bg

    -- Alternate between the two Silence jumpscare decals
    task.spawn(function()
        local images = {
            "rbxassetid://11394027278",
            "rbxassetid://11395249153"
        }
        local startTime = tick()
        local index = 1

        while tick() - startTime < 1.3 and gui.Parent do
            index = (index == 1) and 2 or 1
            face.Image = images[index]

            local scale = math.random(55, 85) / 100
            face.Size = UDim2.new(scale, 0, scale, 0)
            face.Position = UDim2.new(
                0.5 + math.random(-4, 4) / 100,
                0,
                0.5 + math.random(-4, 4) / 100,
                0
            )
            face.Rotation = math.random(-6, 6)

            bg.BackgroundColor3 = (index == 1)
                and Color3.fromRGB(30, 30, 30)
                or Color3.fromRGB(0, 0, 0)

            task.wait(0.04)
        end

        gui:Destroy()
    end)
end

-- 3. Achievement Unlocker Helper
local function UnlockSilenceAchievement()
    local Achievements = require(ReplicatedStorage.Achievements)
    local AchievementUnlock = require(LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.AchievementUnlock)

    local data = {
        Title = "Eyes Closed Ears open",
        Desc = "Stay silent or I wont be heard",
        Reason = "Encounter Silence",
        BadgeId = 132736366212455,
        Category = 10
    }

    local oldJoin = Achievements.Join
    Achievements.Join = data
    AchievementUnlock(nil, "Join")
    Achievements.Join = oldJoin
end

-- 4. Main Silence Spawn Function (V2 Format)
local function SpawnSilence()
    -- Prevent spawning during Seek chase or Room 50 (Figure)
    if workspace:FindFirstChild("SeekMovingNewClone") or workspace.CurrentRooms:FindFirstChild("50") then
        return
    end

    local diedToEntity = false

    local entity = Spawner.Create({
        Entity = {
            Name = "Silence",
            Asset = "rbxassetid://12797525404", -- Alternate chat-command model from original: "11535812658"
            HeightOffset = 0
        },
        Lights = {
            Flicker = {
                Enabled = false, -- Silence gives no light flicker warning
                Duration = 1
            },
            Shatter = true,
            Repair = false
        },
        Earthquake = {
            Enabled = false
        },
        CameraShake = {
            Enabled = true,
            Range = 45, -- Subtle shake only when very close
            Values = {8, 12, 0.1, 1}
        },
        Movement = {
            Speed = 40,
            Delay = 0,
            Reversed = false
        },
        Rebounding = {
            Enabled = false,
            Type = "Ambush",
            Min = 1,
            Max = 1,
            Delay = 0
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
                "You died to who you call Silence",
                "Stay as silent as possible when you suspect its coming, so you know when to hide!",
                "Its slow, but hard to hear",
                "so hide!"
            },
            Cause = "Silence"
        }
    })

    -- Trigger Custom Jumpscare on Lethal Hit
    entity:SetCallback("OnDamagePlayer", function(newHealth)
        if newHealth <= 0 then
            diedToEntity = true
            TriggerSilenceJumpscare()
        end
    end)

    -- Award Achievement on Survival
    entity:SetCallback("OnDespawned", function()
        if not diedToEntity then
            pcall(UnlockSilenceAchievement)
        end
    end)

    entity:Run()
end

-- Run immediately for testing (Original loop timer: every 560 seconds)
SpawnSilence()
