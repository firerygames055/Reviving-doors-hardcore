-- ============================================================
-- CEASE ENTITY — Converted to DoorEntitySpawn spawner
-- ============================================================

-- Load the spawner
local Spawner = loadstring(game:HttpGet(
    'https://raw.githubusercontent.com/MuhXd/DoorSuff/main/OtherSuff/DoorEntitySpawn%2BSource'
))()

-- ------------------------------------------------------------
-- CREATE ENTITY
-- ------------------------------------------------------------
local MyEntity = Spawner.createEntity({
    -- ===== CORE =====
    CustomName        = "Cease",
    Model             = "rbxassetid://12262854624",
    Speed             = 60,
    DelayTime         = 0,
    HeightOffset      = 0,
    CanKill           = true,    -- we handle kills manually in OnEntityMoving
    NoDieOnCrouching  = false,
    NoHiding          = false,
    AntiCrucifix      = false,
    KillRange         = 40,
    OneRoom           = false,
    DieOnLook         = false,
    BreakLights       = false,
    BackwardsMovement = false,

    -- ===== MOVEMENT DEATH =====
    MovementDeath = {
        false,   -- disabled; custom raycast logic kills the player instead
        '1',
    },

    -- ===== LIGHT FLICKER =====
    FlickerLights = {
        false,
        1,
    },

    -- ===== SPAWN CYCLES =====
    Cycles = {
        Min      = 1,
        Max      = 1,
        WaitTime = 3,
    },

    -- ===== CAMERA SHAKE =====
    CamShake = {
        true,                 -- Enabled
        {3, 3, 2, 2},         -- Shake values (from Cease config)
        100,                  -- Start distance
    },

    -- ===== JUMPSCARE =====
    Jumpscare = {
        false,
        {
            Type   = "1",
            Image1 = "rbxassetid://0000000000",
            Image2 = "rbxassetid://0000000000",
            Shake  = false,
            Sound1 = { "0", { Volume = 5 } },
            Sound2 = { "0", { Volume = 1 } },
            Flashing = { false, Color3.fromRGB(255, 255, 255) },
            Tease = { false, Min = 0, Max = 0 },
        },
    },

    -- ===== APPEARANCE / DIALOG =====
    Color            = 'GuidingLight',
    DiffrentMessages = true,
    CustomDialog = {
        {"You died to cease."},
        {"When cease is coming, The lights turn blue!"},
        {"Halt your movement and it won't detect you"},
        {"If you don't stop moving when he arrives he will kill you"},
        {"Good luck"},
    },
})

-- ------------------------------------------------------------
-- HELPERS (shared between callbacks)
-- ------------------------------------------------------------
local TweenService = game:GetService("TweenService")
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")

local function tintCurrentRoomLights()
    local room = workspace.CurrentRooms[game.ReplicatedStorage.GameData.LatestRoom.Value]
    if not room then return end

    local tweenInfo  = TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    local spawnColor = { Color = Color3.new(0, 0, 255) }

    for _, v in pairs(room:GetDescendants()) do
        if v:IsA("Light") then
            TweenService:Create(v, tweenInfo, spawnColor):Play()
        elseif v.Parent and v.Parent.Name == "LightFixture" then
            TweenService:Create(v.Parent, tweenInfo, spawnColor):Play()
        end
    end
end

local function playSpawnSound()
    task.spawn(function()
        local rawUrl   = "https://github.com/firerygames055/Random-stuff/raw/refs/heads/main/Cease_lights.mp3.mpeg"
        local fileName = "cease spawn light tint.mpeg"

        local ok, err = pcall(function()
            writefile(fileName, game:HttpGet(rawUrl))

            local sound = Instance.new("Sound")
            sound.SoundId = getcustomasset(fileName)
            sound.Volume  = 1
            sound.Parent  = workspace
            sound:Play()
        end)
        if not ok then warn("[Cease] sound failed: " .. tostring(err)) end
    end)
end

-- ------------------------------------------------------------
-- CUSTOM CALLBACKS (replacing old entity:SetCallback)
-- ------------------------------------------------------------

-- Raycast loop handle so we can disconnect on despawn
local raycastLoop

MyEntity.Debug.OnEntitySpawned = function()
    print("Cease spawned")

    -- 1) Play the light-tint sound
    playSpawnSound()

    -- 2) Tint all lights in the current room blue
    tintCurrentRoomLights()

    -- 3) Begin the custom kill-on-movement raycast
    repeat task.wait() until MyEntity.Model
    local ceaseModel = MyEntity.Model

    local hitboxRange = 120
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = { ceaseModel }

    raycastLoop = RunService.Heartbeat:Connect(function()
        local ok, pivot = pcall(function() return ceaseModel:GetPivot().Position end)
        if not ok or not pivot then return end

        for _, player in ipairs(Players:GetPlayers()) do
            local chr = player.Character
            if chr then
                local hrp      = chr:FindFirstChild("HumanoidRootPart")
                local humanoid = chr:FindFirstChild("Humanoid")
                if hrp and humanoid and humanoid.Health > 0 then
                    local direction = (hrp.Position - pivot)
                    if direction.Magnitude > 0 then
                        local rayResult = workspace:Raycast(pivot, direction.Unit * hitboxRange, params)
                        if rayResult and rayResult.Instance
                           and rayResult.Instance:IsDescendantOf(chr) then
                            local movingByInput    = humanoid.MoveDirection.Magnitude > 0.1
                            local movingByVelocity = hrp.AssemblyLinearVelocity.Magnitude > 2
                            if movingByInput and movingByVelocity then
                                humanoid.Health = 0
                                print(player.Name .. " was killed by Cease (moved while watched)")

                                local stats = game.ReplicatedStorage:FindFirstChild("GameStats")
                                if stats then
                                    local ps = stats:FindFirstChild("Player_" .. player.Name)
                                    if ps and ps:FindFirstChild("Total")
                                       and ps.Total:FindFirstChild("DeathCause") then
                                        ps.Total.DeathCause.Value = "Cease"
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end

MyEntity.Debug.OnEntityDespawned = function()
    print("Cease despawned")

    if raycastLoop then
        raycastLoop:Disconnect()
        raycastLoop = nil
    end

    -- Light effect on despawn (same tint as spawn, per original script)
    tintCurrentRoomLights()

    -- Achievement
    local ok, achievementGiver = pcall(function()
        return loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/Idk-lol2/a-60aa/refs/heads/main/fix%20bage.txt"
        ))()
    end)
    if ok and type(achievementGiver) == "function" then
        achievementGiver({
            Title  = "Get out of the way",
            Desc   = "Halt!",
            Reason = "Encounter Cease",
            Image  = "rbxassetid://104367200417966",
        })
    else
        warn("[Cease] achievement giver failed to load")
    end
end

MyEntity.Debug.OnDeath = function()
    warn("Player died to Cease")
end

-- ------------------------------------------------------------
-- RUN IT
-- ------------------------------------------------------------
Spawner.runEntity(MyEntity)
