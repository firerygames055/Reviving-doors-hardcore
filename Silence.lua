-- ====== Load the spawner ======
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()

-- ====== Create entity ======
local entity = Spawner:Create({
    Entity = {
        Name = "Silence",
        Asset = "rbxassetid://12797525404", 
        HeightOffset = 0
    },
    Movement = {
        Speed = 40,
        Delay = 0,
        Reversed = false
    },
    Damage = {
        Enabled = true,
        Range = 50,
        Amount = 125,
        IgnoreHiding = false,
        DeathDelay = 0
    },
    Rebounding = {
        Enabled = false,
        Type = "Ambush", -- "Ambush" or "Blitz"
        Min = 1,
        Max = 1,
        Delay = 0
    },
    Lights = {
        Flicker = {
            Enabled = false,
            Duration = 0
        },
        Shatter = true,
        Repair = false
    },
    Earthquake = {
        Enabled = false
    },
    CameraShake = {
        Enabled = false,
        Range = 100,
        Values = {1.5, 20, 0.1, 1} -- Magnitude, Roughness, FadeIn, FadeOut
    },
    Crucifixion = {
        Type = "Curious", -- "Curious" or "Guiding"
        Enabled = true,
        Range = 40,
        Resist = false,
        Break = true
    },
    Death = {
        Type = "Guiding", -- "Guiding" or "Curious"
        Hints = {"You died to who you call Silence",
                 "Stay as silent as possible when you suspect its coming, so you know when to hide!",
                 "Its slow, but hard to hear",
                 "so hide!"},
        Cause = "Silence"
    },
    -- >>> Built-in jumpscare config <<<
    Jumpscare = {
        Enabled = true,
        Image1 = "rbxassetid://0", -- tease face
        Image2 = "rbxassetid://0", -- final scare face
        Shake = true,
        Sound1 = {18459521002, {Volume = 3}},
        Sound2 = {18459521002, {Volume = 3}},
        Flashing = { false, Color3.fromRGB(27,24,88) },
        Tease = { false, Min = 19.5, Max = 19.5 }
    }
})

-- ====== Debug Callbacks ======

entity.Debug.OnSpawned = function()
    print("Entity has spawned")
end

entity.Debug.OnStartMoving = function()
    print("Entity has started moving")
end

entity.Debug.OnReachedNode = function(node)
    print("Entity reached node:", node)
end

entity.Debug.OnEnterRoom = function(room, firstTime)
    if firstTime then
        print("Entity entered room:", room.Name, "(first time)")
    else
        print("Entity entered room:", room.Name, "(again)")
    end
end

entity.Debug.OnLookAt = function(lineOfSight)
    if lineOfSight then
        print("Player is looking at entity")
    else
        print("Player view is obstructed")
    end
end

entity.Debug.OnRebounding = function(startOfRebound)
    if startOfRebound then
        print("Entity has started rebounding")
    else
        print("Entity has finished rebounding")
    end
end

entity.Debug.OnDespawning = function()
    print("Entity is despawning")
end

entity.Debug.OnDespawned = function()
--- load giver
local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()

--- display achievement
achievementGiver({
    Title = "Eyes closed eyes open",
    Desc = "Stay silent and l won't be heard",
    Reason = "Encounter and survive a rare entity known as silence",
    Image = "rbxassetid://72880069448778"
})
end

entity.Debug.OnDamagePlayer = function(newHealth)
    if newHealth <= 0 then
        print("Entity has killed the player")
    else
        print("Entity has damaged the player, new health:", newHealth)
    end
end
-- ====== Run Entity ======
Spawner:Run(entity)
