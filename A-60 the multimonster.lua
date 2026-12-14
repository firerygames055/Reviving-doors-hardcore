-- Load Vynixu Entity Spawner V2
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/DOORS-Entity-Spawner-V2/main/init.luau"))()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local CameraShaker = require(ReplicatedStorage:WaitForChild("CameraShaker"))

-- Shared shaker (created lazily on despawn)
local a60Shaker = nil

local entity = Spawner:Create({
    Entity = {
        Name = "A-60",
        Asset = "rbxassetid://114689754707968",
        HeightOffset = 0.5
    },
    Lights = {
        Flicker = { Enabled = true, Duration = 3 },
        Shatter = true,
        Repair = false
    },
    Earthquake = { Enabled = false },
    CameraShake = {
        Enabled = false,   -- we drive our own shake on despawn
        Range = 100,
        Values = {3, 15, 0.1, 1}
    },
    Movement = {
        Speed = 350,
        Delay = 3,
        Reversed = false
    },
    Rebounding = {
        Enabled = true,
        Type = "Ambush",
        Min = 2,
        Max = 4,
        Delay = 2
    },
    Damage = {
        Enabled = false,
        Range = 50,
        Amount = 0
    },
    Death = {
        Type = "Guiding",
        Hints = {
            "You died to who you call A-60.",
            "It rebounds — don't leave your hiding spot too early.",
            "Listen for the scream to know it's coming back."
        },
        Cause = "A-60"
    }
})

-- Load achievement giver ONCE at top level
local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()

-- ============================================================
-- A-60 DESPAWN EFFECTS (red flash + shake + loud sound)
-- ============================================================

local function playA60DespawnEffects()
    -- 1) Loud despawn sound
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://7757472223"
    sound.Pitch = 0.1
    sound.Volume = 10
    sound.Parent = workspace
    sound:Play()
    Debris:AddItem(sound, 25)

    -- Tween its volume down over 2s
    TweenService:Create(sound, TweenInfo.new(2), { Volume = 0 }):Play()

    -- 2) Red ColorCorrectionEffect, tweened back to normal
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "A60Despawn"
    cc.TintColor = Color3.fromRGB(255, 0, 4)
    cc.Saturation = -0.7
    cc.Contrast = 0.2
    cc.Parent = Lighting
    Debris:AddItem(cc, 40)

    TweenService:Create(cc, TweenInfo.new(2), {
        TintColor = Color3.fromRGB(255, 255, 255),
        Saturation = 0,
        Contrast = 0
    }):Play()

    -- 3) Camera shake (6-arg ShakeOnce, same style as hardcore script)
    if not a60Shaker then
        a60Shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(a)
            workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * a
        end)
        a60Shaker:Start()
    end
    a60Shaker:ShakeOnce(5, 45, 0.1, 20, 2, 20)

    -- Clean up the shaker after the shake is well past done
    task.delay(25, function()
        if a60Shaker then
            a60Shaker:Stop()
            a60Shaker = nil
        end
    end)
end

entity.Debug.OnEntitySpawned = function(ent)
    print("A-60 spawned")
end

entity.Debug.OnEntityDespawned = function(ent)
    print("A-60 despawned")

    -- Run the despawn effects FIRST
    playA60DespawnEffects()

    -- Then grant achievement if player survived
    local char = game.Players.LocalPlayer.Character
    local humanoid = char and char:FindFirstChildWhichIsA("Humanoid")
    if humanoid and humanoid.Health > 0 then
        achievementGiver({
            Title = "A nostalgic fright...",
            Desc = "Might Come back...",
            Reason = "Encounter and survive the rare Entity called A-60",
            Image = "rbxassetid://11394048190"
        })
    end
end

entity.Debug.OnDeath = function()
    print("Player died to A-60")
end

Spawner:Run(entity)
