-- =========================================================================
-- COMPLETE STANDALONE REBOUND SCRIPT (Extracted from DOORS Hardcore)
-- Includes: Model, 3 GitHub Audio Tracks, Warning Effects, Backwards AI,
-- Raycast Kill Check, 2D Static Jumpscare, Death Hint, & Achievement Unlock
-- =========================================================================

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local LocalPlayer = Players.LocalPlayer

-- 1. Camera Shaker Setup
local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

-- 2. GitHub Audio Loader
local function getGitSound(url, fileName)
    local path = fileName .. ".mp3"
    if not isfile(path) then
        local success, data = pcall(function()
            return game:HttpGet(url)
        end)
        if success and data then
            writefile(path, data)
        else
            warn("[Rebound] Failed to download audio: " .. url)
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

-- Exact GitHub Audio URLs from dump (lines 51-55)
local movingSoundBase = getGitSound(
    "https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundMoving.mp3",
    "ReboundMoving"
)
local murderSoundBase = getGitSound(
    "https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundMurder.mp3",
    "ReboundMurder"
)
local warningSoundBase = getGitSound(
    "https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundWarning.mp3",
    "ReboundWarning"
)

-- 3. Load Rebound Model (Asset ID from line 18 of dump)
local reboundModelBase = game:GetObjects("rbxassetid://12254145022")[1]

-- 4. Achievement Unlock Function ("Out Of Many Rebounds" - lines 798-823)
local achievementUnlocked = false
local function unlockReboundAchievement()
    if achievementUnlocked then return end
    achievementUnlocked = true

    pcall(function()
        local AchievementUnlock = require(LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.AchievementUnlock)
        local AchievementsData = require(ReplicatedStorage.Achievements)

        if AchievementsData.Join then
            AchievementsData.Join.Title = "Out Of Many Rebounds"
            AchievementsData.Join.Desc = "Back for more!"
            AchievementsData.Join.Reason = "Encounter Rebound."
            AchievementsData.Join.BadgeId = 128009990396902
            AchievementsData.Join.Category = 10
        end

        AchievementUnlock(nil, "Join")
    end)
end

-- 5. Custom 2D Static Jumpscare & Death Hint (lines 687-758)
local function triggerReboundJumpscare(movingSound, modelInstance)
    if movingSound then
        movingSound:Stop()
    end

    local jsGui = Instance.new("ScreenGui")
    jsGui.Name = "ReboundJs"
    jsGui.IgnoreGuiInset = true
    jsGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local static = Instance.new("ImageLabel", jsGui)
    static.Name = "Static"
    static.BackgroundColor3 = Color3.fromRGB(0, 63, 139)
    static.BackgroundTransparency = 1
    static.BorderSizePixel = 0
    static.Size = UDim2.new(1, 0, 1, 0)
    static.Image = "rbxassetid://236543215"
    static.ImageColor3 = Color3.fromRGB(0, 255, 255)
    static.ImageTransparency = 1

    local face = Instance.new("ImageLabel", jsGui)
    face.Name = "Rebound"
    face.BackgroundTransparency = 1
    face.BorderSizePixel = 0
    face.Position = UDim2.new(0.486631036, 0, 0.479363143, 0)
    face.Size = UDim2.new(0.0267379656, 0, 0.0387096703, 0)
    face.Image = "rbxassetid://10914800940"

    -- Rapid static texture & rotation flicker loop
    local flickering = true
    task.spawn(function()
        while flickering and static.Parent do
            static.Image = "rbxassetid://236543215"
            task.wait(0.02)
            static.Rotation = 0
            task.wait(0.02)
            static.Rotation = 180
            task.wait(0.02)
            static.Image = "rbxassetid://236777652"
            task.wait(0.02)
            static.Rotation = 0
            task.wait(0.02)
            static.Rotation = 180
            task.wait(0.02)
        end
    end)

    -- Play jumpscare scream & expand face across screen
    local scream
    if murderSoundBase then
        scream = murderSoundBase:Clone()
        scream.Parent = workspace
        scream.Volume = 2
        scream:Play()
    end

    TweenService:Create(static, TweenInfo.new(0.2), {
        BackgroundTransparency = 0,
        ImageTransparency = 0.8
    }):Play()

    TweenService:Create(face, TweenInfo.new(0.2), {
        Size = UDim2.new(2.12834215, 0, 3.08128953, 0),
        Position = UDim2.new(-0.586452842, 0, -1.25140607, 0)
    }):Play()

    -- Deal lethal damage & fire Guiding Light Death Hint
    task.wait(0.3)
    local char = LocalPlayer.Character
    if char and char:FindFirstChildWhichIsA("Humanoid") then
        char:FindFirstChildWhichIsA("Humanoid"):TakeDamage(100)
        pcall(function()
            ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = "Rebound"
            firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
                "You died to who you call Rebound...",
                "He makes his presence known and keeps coming back...",
                "Hide when this happens!",
            }, "Blue")
        end)
    end

    -- Fade out jumpscare & clean up
    task.wait(0.5)
    TweenService:Create(static, TweenInfo.new(0.5), {
        BackgroundTransparency = 1,
        ImageTransparency = 1
    }):Play()
    TweenService:Create(face, TweenInfo.new(0.5), {
        ImageTransparency = 1
    }):Play()

    task.wait(1)
    flickering = false
    if scream then scream:Destroy() end
    if modelInstance then modelInstance:Destroy() end
    jsGui:Destroy()
end

-- 6. Line-of-Sight Raycast Check (50 studs)
local function canSeePlayer(part, range)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end

    local origin = part.Position
    local direction = (char.HumanoidRootPart.Position - origin).Unit * range
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = { part.Parent }
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local result = workspace:Raycast(origin, direction, rayParams)
    if result and result.Instance and result.Instance:IsDescendantOf(char) then
        return true
    end
    return false
end

-- 7. Single Rebound Pass (Spawns at LatestRoom + 1 and moves backwards to Room 0)
local function runReboundPass()
    if not reboundModelBase then
        warn("[Rebound] Model failed to load!")
        return false
    end

    local latestRoomVal = ReplicatedStorage.GameData.LatestRoom.Value
    local startRoom = workspace.CurrentRooms:FindFirstChild(tostring(latestRoomVal + 1))
        or workspace.CurrentRooms:FindFirstChild(tostring(latestRoomVal))
    if not startRoom or not startRoom:FindFirstChild("RoomExit") then return false end

    local entityModel = reboundModelBase:Clone()
    entityModel.Parent = workspace

    local reboundPart = entityModel:FindFirstChild("Rebound") or entityModel:FindFirstChildWhichIsA("BasePart")
    reboundPart.CanCollide = false
    reboundPart.Anchored = true

    task.wait(4)

    local movingSound
    if movingSoundBase then
        movingSound = movingSoundBase:Clone()
        movingSound.Parent = reboundPart
        movingSound.Volume = 9
        movingSound.Looped = true
        movingSound:Play()
    end

    reboundPart.CFrame = startRoom.RoomExit.CFrame
    task.wait(1)

    local active = true
    local killedPlayer = false

    -- Proximity shake & kill detection loop
    task.spawn(function()
        while active and reboundPart.Parent do
            task.wait(0.2)
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local dist = (reboundPart.Position - char.HumanoidRootPart.Position).Magnitude
                if dist <= 50 then
                    camShake:ShakeOnce(9, 8, 0.1, 2, 1, 6)
                end

                local isHiding = char:GetAttribute("Hiding")
                if not isHiding and not killedPlayer and canSeePlayer(reboundPart, 50) then
                    killedPlayer = true
                    active = false
                    triggerReboundJumpscare(movingSound, entityModel)
                    break
                end
            end
        end
    end)

    -- Move backwards through rooms to Room 0 (2 seconds per room)
    local heightOffset = Vector3.new(0, 0.6, 0)
    for roomNum = latestRoomVal + 1, 0, -1 do
        if not active then break end
        local room = workspace.CurrentRooms:FindFirstChild(tostring(roomNum))
        if room and room:FindFirstChild("RoomEntrance") then
            local tween = TweenService:Create(reboundPart, TweenInfo.new(2, Enum.EasingStyle.Linear), {
                CFrame = room.RoomEntrance.CFrame + heightOffset
            })
            tween:Play()
            tween.Completed:Wait()
        end
    end

    active = false
    if entityModel and entityModel.Parent then
        entityModel:Destroy()
    end

    return not killedPlayer
end

-- 8. Full Rebound Event Sequence
local function spawnRebound()
    -- Play warning sound
    if warningSoundBase then
        local warnSound = warningSoundBase:Clone()
        warnSound.Parent = workspace
        warnSound.Volume = 7
warnSound:Play()
Debris:AddItem(warnSound, 10)
end

-- Blue ColorCorrection warning flash
local cc = Instance.new("ColorCorrectionEffect", game.Lighting)
cc.Name = "Warn"
cc.TintColor = Color3.fromRGB(65, 138, 255)
cc.Saturation = -0.7
cc.Contrast = 0.2
Debris:AddItem(cc, 24)
TweenService:Create(cc, TweenInfo.new(6), {
TintColor = Color3.fromRGB(255, 255, 255),
Saturation = 0,
Contrast = 0
}):Play()
camShake:ShakeOnce(10, 3, 0.1, 6, 2, 0.5)
-- Initial attack pass
local survived = runReboundPass()
if not survived then return end
-- 3 additional door-triggered rebounds
local reboundsLeft = 3
while reboundsLeft > 0 do
ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
task.wait(2)
reboundsLeft -= 1
survived = runReboundPass()
if not survived then return end
end
-- Award achievement once all 4 passes are survived
unlockReboundAchievement()
end
-- Execute immediately
spawnRebound()
