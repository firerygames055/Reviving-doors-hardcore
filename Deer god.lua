-- Load Vynixu Entity Spawner V2
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/DOORS-Entity-Spawner-V2/main/init.luau"))()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CameraShaker = require(ReplicatedStorage:WaitForChild("CameraShaker"))

-- Shared state
local shaker = nil
local shakeLoopRunning = false
local SHAKE_INTERVAL = 1

local function startShakeLoop()
    if shakeLoopRunning then return end
    shakeLoopRunning = true
    task.spawn(function()
        while shakeLoopRunning do
            if shaker then
                shaker:ShakeOnce(9, 8, 0.1, 2, 1, 6)
            end
            task.wait(SHAKE_INTERVAL)
        end
    end)
end

local function stopShakeLoop()
    shakeLoopRunning = false
    if shaker then
        pcall(function() shaker:Stop() end)
    end
end

local entity = Spawner:Create({
    Entity = {
        Name = "Deer god",
        Asset = "rbxassetid://78108060996767",
        HeightOffset = 0
    },
    Lights = {
        Flicker = { Enabled = true, Duration = 40 },
        Shatter = true,
        Repair = false
    },
    Earthquake = { Enabled = false },
    CameraShake = {
        Enabled = false,
        Range = 100,
        Values = {1.5, 20, 0.1, 1}
    },
    Movement = {
        Speed = 25,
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
        Amount = 125
    },
    Death = {
        Type = "Guiding",
        Hints = {
            "You died to whom you call The Deer God",
            "Closets Wont work! So try running",
            "Its form is incomprehensible to a human upclose...",
            "..-so avoid Eye Contact"
        },
        Cause = "Deer god"
    }
})

-- Load achievement giver ONCE at top level
local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()

entity.Debug.OnEntitySpawned = function(ent)
    if not shaker then
        shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(a)
            workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * a
        end)
        shaker:Start()
    end
    startShakeLoop()
end

entity.Debug.OnEntityDespawned = function(ent)
    stopShakeLoop()
    if shaker then
        shaker:Stop()
        shaker = nil
    end

    -- Grant achievement ONLY after despawn, and only if still alive
    local char = game.Players.LocalPlayer.Character
    local humanoid = char and char:FindFirstChildWhichIsA("Humanoid")
    if humanoid and humanoid.Health > 0 then
        achievementGiver({
            Title = "Last Chance Too Look Away",
            Desc = "Why are you running?",
            Reason = "Survive the rare Entity called Dear God",
            Image = "rbxassetid://114825307168774"
        })
    end
end

entity.Debug.OnDeath = function()
    print("Player died to entity")
end

Spawner:Run(entity)
