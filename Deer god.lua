-- Standalone Deer God Spawner (Extracted & Reconstructed from DOORS Hardcore)
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/DripCapybara/Test/main/Doors/Backup/Source.lua"))()
local CameraShaker = require(game.ReplicatedStorage.CameraShaker)

-- 1. GitHub Audio Loader for "Followed..mp3"
local function getGitSound(url, fileName)
    local path = fileName .. ".mp3"
    if not isfile(path) then
        local success, audioData = pcall(function()
            return game:HttpGet(url)
        end)
        if success and audioData then
            writefile(path, audioData)
        else
            warn("Failed to download Deer God audio from GitHub: " .. url)
            return nil
        end
    end

    local sound = Instance.new("Sound")
    local assetFunc = getcustomasset or getsynasset
    if assetFunc then
        sound.SoundId = assetFunc(path)
    end
    return sound
end

local baseAmbience = getGitSound(
    "https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/Followed.mp3",
    "followed"
)

-- 2. Camera Shaker Setup
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

local achievementUnlocked = false

-- 3. Deer God Spawn Function
local function spawnDeerGod()
    local entity = Spawner.createEntity({
        CustomName = "Dear God",
        Model = "rbxassetid://12262883448",
        Speed = 25,
        DelayTime = 0,
        HeightOffset = 0,
        CanKill = true,
        KillRange = 50,
        BreakLights = true,
        BackwardsMovement = false,
        FlickerLights = {
            true, -- Enabled
            1,    -- Duration
        },
        Cycles = {
            Min = 1,
            Max = 1,
            WaitTime = 0,
        },
        CamShake = {
            true,
            {3.5, 20, 0.1, 1},
            100,
        },
        Jumpscare = {
            false, -- Disabled in original Hardcore mode
        },
        CustomDialog = {
            "You died to who you call Dear God...",
            "Keep running and do not look back!",
        },
    })

    -- Clone the preloaded "followed" sound
    local ambienceSound
    if baseAmbience then
        ambienceSound = baseAmbience:Clone()
        ambienceSound.Name = "DeerGodAmbience"
        ambienceSound.Volume = 0
        ambienceSound.Looped = true
        ambienceSound.Parent = workspace
    end

    entity.Debug.OnEntitySpawned = function()
        if ambienceSound then
            ambienceSound:Play()
            game.TweenService:Create(ambienceSound, TweenInfo.new(2), { Volume = 0.7 }):Play()
        end
        camShake:ShakeSustain(CameraShaker.Presets.Earthquake)
    end

    entity.Debug.OnEntityDespawned = function()
        camShake:StopSustained(5)
        if ambienceSound then
            local fadeOut = game.TweenService:Create(ambienceSound, TweenInfo.new(2), { Volume = 0, Pitch = 0 })
            fadeOut:Play()
            fadeOut.Completed:Connect(function()
                ambienceSound:Destroy()
            end)
        end

        if not achievementUnlocked then
            achievementUnlocked = true
            -- Original Hardcore Achievement Data:
            -- Title: "Last Chance To Look Away"
            -- Description: "Why are you running?"
            -- Reason: "Survive the rare Entity called Dear God"
            -- BadgeId: 114825307168774
        end
    end

    Spawner.runEntity(entity)
end

-- Execute immediately when called
spawnDeerGod()
