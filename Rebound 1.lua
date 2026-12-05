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
    CustomName        = "Rebound",        -- Name of your entity
    Model             = "rbxassetid://114214973005691", -- Your model's asset ID
    Speed             = 100,                     -- Movement speed
    DelayTime         = 5,                       -- Spawn delay (seconds)
    HeightOffset      = 0,                       -- Vertical offset
    CanKill           = true,                    -- Can kill the player?
    NoDieOnCrouching  = false,                   -- true = crouching won't save you
    NoHiding          = false,                   -- true = hiding won't save you
    AntiCrucifix      = false,                   -- true = crucifix won't work
    KillRange         = 50,                      -- Kill distance (studs)
    OneRoom           = false,                   -- true = spawns only in one room
    DieOnLook         = false,                   -- true = looking at it kills you
    BreakLights       = false,                   -- true = breaks lights
    BackwardsMovement = false,                   -- true = moves backwards

    -- ===== MOVEMENT DEATH =====
    MovementDeath = {
        false,   -- [1] Enabled?
        '1',     -- [2] '1' = Instant (not looked at) | '2' = Only when looked at
    },

    -- ===== LIGHT FLICKER =====
    FlickerLights = {
        false,   -- [1] Enabled?
        1,       -- [2] Duration (seconds)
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
        100,                  -- [3] Start distance (studs)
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
                "0",
                { Volume = 5 },
            },
            Sound2 = {
                "0",
                { Volume = 1 },
            },
            Flashing = {
                false,
                Color3.fromRGB(255, 255, 255),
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
        {"You died to an entity known as Rebound"},
        {"After it's intial spawn it will keep coming for the next 3 rooms"},
        {"Hide when it does this"},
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
      loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Rebound%20warning.lua"))()
    end)
end

MyEntity.Debug.OnEntityDespawned = function()
    task.spawn(function()
		game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Rebound%202"))()
	end)
end

MyEntity.Debug.OnEntityStartMoving = function()
    	task.spawn(function()
		local rawUrl = "https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundMoving.mp3"
	local fileName = "Rebound_Moving.mp3"
	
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
    task.spawn(function()
      loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Rebounds%20jumpscare"))()
    end)
end

-- ------------------------------------------------------------
-- RUN IT
-- ------------------------------------------------------------
Spawner.runEntity(MyEntity)
