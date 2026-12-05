-- ============================================================
-- BLANK ENTITY SPAWNER TEMPLATE
-- Fill in the placeholders and run.
-- ============================================================

-- Load the spawner
local Spawner = loadstring(game:HttpGet(
    'https://raw.githubusercontent.com/MuhXd/DoorSuff/main/OtherSuff/DoorEntitySpawn%2BSource'
))()

-- ------------------------------------------------------------
-- CREATE ENTITY (edit everything below)
-- ------------------------------------------------------------
local MyEntity = Spawner.createEntity({
    -- ===== CORE =====
    CustomName        = "Deer god",        -- Name of your entity
    Model             = "rbxassetid://12262883448", -- Your model's asset ID
    Speed             = 25,                      -- Movement speed
    DelayTime         = 0,                       -- Spawn delay (seconds)
    HeightOffset      = 0,                       -- Vertical offset
    CanKill           = true,                    -- Can kill the player?
    NoDieOnCrouching  = false,                   -- true = crouching won't save you
    NoHiding          = true,                    -- true = hiding won't save you
    AntiCrucifix      = false,                   -- true = crucifix won't work
    KillRange         = 50,                      -- Kill distance (studs)
    OneRoom           = false,                   -- true = spawns only in one room
    DieOnLook         = true,                   -- true = looking at it kills you
    BreakLights       = true,                   -- true = breaks lights
    BackwardsMovement = false,                   -- true = moves backwards

    -- ===== MOVEMENT DEATH =====
    MovementDeath = {
        false,   -- [1] Enabled?
        '1',     -- [2] '1' = Instant (not looked at) | '2' = Only when looked at
    },

    -- ===== LIGHT FLICKER =====
    FlickerLights = {
        true,   -- [1] Enabled?
        40,       -- [2] Duration (seconds)
    },

    -- ===== SPAWN CYCLES =====
    Cycles = {
        Min      = 1,
        Max      = 1,
        WaitTime = 0,
    },

    -- ===== CAMERA SHAKE =====
    CamShake = {
        false,                -- [1] Enabled?
        {3.5, 20, 0.1, 1},    -- [2] Shake values
        40,                  -- [3] Start distance (studs)
    },

    -- ===== JUMPSCARE =====
    Jumpscare = {
        false,   -- [1] Enabled?
        {
            Type   = "1",  -- "1"/"Normal" | "2"/"Pop" | "3"/"Rebound"
            Image1 = "rbxassetid://0000000000",
            Image2 = "rbxassetid://0000000000",
            Shake  = false,
            Sound1 = {
                "10483790459",
                { Volume = 5 },
            },
            Sound2 = {
                "0",
                { Volume = 1 },
            },
            Flashing = {
                false,
                Color3.fromRGB(37, 24, 88),
            },
            Tease = {
                false,
                Min = 0,
                Max = 0,
            },
        },
    },

    -- ===== APPEARANCE / DIALOG =====
    Color            = 'GuidingLight',  -- 'GuidingLight' (Blue) | 'CuriousLight' (Yellow)
    DiffrentMessages = true,
    CustomDialog = {
        {"You died to an entity known as Deer God."},
        {"Closets don't work so try running!"}
        {"It's form is also incomprehensible to the human eye"}
        {"So avoid eye contact"}
    },
})

-- ------------------------------------------------------------
-- DEBUG HOOKS (optional — delete or edit)
-- ------------------------------------------------------------

MyEntity.Debug.OnEntityMoving = function(Invincible, Hiding, plrCollisionPoint)
    print("Invincible:", Invincible, "Hiding:", Hiding, "Collision:", plrCollisionPoint)
end

MyEntity.Debug.OnEntitySpawned = function()
     task.spawn(function()
        local rawUrl = "https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/Followed.mp3"
    local fileName = "deer_god_ambience.mp3"
    
    -- Download the raw audio bytes from GitHub and save locally
    local audioData = game:HttpGet(rawUrl)
    writefile(fileName, audioData)
    
    -- Create a Sound instance and play it using the custom asset path
    local sound = Instance.new("Sound")
    sound.SoundId = getcustomasset(fileName)
    sound.Volume = 1
    sound.Parent = workspace
    
    sound:Play()
    end)
end

MyEntity.Debug.OnEntityDespawned = function()
       local Achievements = loadstring(game:HttpGet("https://raw.githubusercontent.com/MuhXd/Models/main/RegularVynixu's%20Achievement%20Modifyer"))()
local Achievements = {
    Title = "Last chance to look away", -- Made by MuhammadGames and Volta
    Desc = "Why are you running?",
    Reason = "Encounter and survive a rare entity known as Deer god",
    Image = "rbxassetid://114825307168774",
}
     task.spawn(function()
        local found = false
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Sound") and obj.Name == "deer_god_ambience.mp3" then
                obj:Stop()
                obj:Destroy()
                found = true
            end
        end
        if not found then
            warn("[Audio] No deer_god_ambience sound found in workspace.")
        end
    end)
end

MyEntity.Debug.OnEntityStartMoving = function()
    print("Entity started moving")
end

MyEntity.Debug.OnEntityFinishedRebound = function()
    print("Entity finished rebound")
end

MyEntity.Debug.OnEntityEnteredRoom = function(entityTable, room)
    print("Entity entered room:", room)
end

MyEntity.Debug.OnLookAtEntity = function()
    print("Player looked at entity")
end

MyEntity.Debug.OnDeath = function()
    warn("Player died to YourEntityName")
end

-- ------------------------------------------------------------
-- RUN IT
-- ------------------------------------------------------------
Spawner.runEntity(MyEntity)
