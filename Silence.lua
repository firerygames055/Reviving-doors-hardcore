-- Load Vynixu Entity Spawner V2
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/DOORS-Entity-Spawner-V2/main/init.luau"))()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local entity = Spawner:Create({
    Entity = {
        Name = "Silence",
        Asset = "rbxassetid://12797525404",
        HeightOffset = 0
    },
    Lights = {
        Flicker = { Enabled = true, Duration = 6 },
        Shatter = true,
        Repair = false
    },
    Earthquake = { Enabled = false },
    CameraShake = {
        Enabled = false,
        Range = 10,
        Values = {1.5, 20, 0.1, 1}
    },
    Movement = {
        Speed = 40,
        Delay = 0,
        Reversed = false
    },
    Rebounding = {
        Enabled = false,
        Min = 1,
        Max = 1,
        Delay = 2
    },
    Damage = {
        Enabled = true,
        Range = 50,
        Amount = 100
    },
    Death = {
        Type = "Curious",
        Hints = {
            "You died to who you call Silence",
            "Stay as silent as possible when you suspect its coming, so you know when to hide!",
            "Its slow, but hard to hear",
            "so hide!"
        },
        Cause = "Silence"
    }
})

-- Load achievement giver ONCE at top level
local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()

-- ============================================================
-- SILENCE JUMPSCARE (2 second flash matching 2s audio)
-- ============================================================

local function playSilenceJumpscare()
    local gui = Instance.new("ScreenGui")
    gui.Name = "SilenceJumpscare"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9999
    gui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

    local flash = Instance.new("Frame")
    flash.Size = UDim2.new(1, 0, 1, 0)
    flash.Position = UDim2.new(0, 0, 0, 0)
    flash.BackgroundColor3 = Color3.fromRGB(37, 24, 88)
    flash.BackgroundTransparency = 0
    flash.BorderSizePixel = 0
    flash.Parent = gui

    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://116282238939992"
    sound.Volume = 5
    sound.Parent = gui
    sound:Play()

    local colorA = Color3.fromRGB(37, 24, 88)
    local colorB = Color3.fromRGB(0, 0, 0)
    local flashDuration = 2 -- matches the 2 second audio
    local interval = 0.08

    task.spawn(function()
        local elapsed = 0
        local toggle = false

        while elapsed < flashDuration do
            toggle = not toggle
            flash.BackgroundColor3 = toggle and colorA or colorB
            task.wait(interval)
            elapsed += interval
        end

        -- Snap to black at the end of the audio, then fade out
        flash.BackgroundColor3 = colorB
        TweenService:Create(flash, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
        task.wait(0.4)
        gui:Destroy()
    end)
end

entity.Debug.OnEntitySpawned = function(ent)
    print("Silence spawned")
end

entity.Debug.OnEntityDespawned = function(ent)
    print("Silence despawned")

    local char = game.Players.LocalPlayer.Character
    local humanoid = char and char:FindFirstChildWhichIsA("Humanoid")
    if humanoid and humanoid.Health > 0 then
        achievementGiver({
            Title = "Eyes Closed Ears open",
            Desc = "Stay silent or I wont be heard",
            Reason = "Encounter Silence",
            Image = "rbxassetid://72880069448778"
        })
    end
end

entity.Debug.OnDeath = function()
    print("Player died to Silence")
    playSilenceJumpscare()
end

Spawner:Run(entity)
