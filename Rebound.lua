-- Standalone Rebound Spawner (Extracted & Reconstructed from DOORS Hardcore)
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

-- 1. GitHub Audio Loader
local function getGitSound(url, fileName)
    local path = fileName .. ".mp3"
    if not isfile(path) then
        local success, data = pcall(function()
            return game:HttpGet(url)
        end)
        if success and data then
            writefile(path, data)
        else
            warn("Failed to load Rebound audio: " .. url)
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

-- Exact Rebound Audio Links from your dump (lines 51-55)
local movingSoundBase = getGitSound("https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundMoving.mp3", "ReboundMoving")
local murderSoundBase = getGitSound("https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundMurder.mp3", "ReboundMurder")
local warningSoundBase = getGitSound("https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundWarning.mp3", "ReboundWarning")

-- Load Rebound Model (Asset ID from line 18 of your dump)
local reboundModelBase = game:GetObjects("rbxassetid://12254145022")[1]

-- 2. Custom Jumpscare Function
local function triggerReboundJumpscare(movingSound, modelInstance)
    if movingSound then movingSound:Stop() end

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
    face.Position = UDim2.new(0.4866, 0, 0.4793, 0)
    face.Size = UDim2.new(0.0267, 0, 0.0387, 0)
    face.Image = "rbxassetid://10914800940"

    -- Static flicker loop
    local running = true
    task.spawn(function()
        while running and static.Parent do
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

    -- Play Jumpscare Sound & Animation
    local scream
    if murderSoundBase then
        scream = murderSoundBase:Clone()
        scream.Parent = workspace
        scream.Volume = 2
        scream:Play()
    end

    TweenService:Create(static, TweenInfo.new(0.2), { BackgroundTransparency = 0, ImageTransparency = 0.8 }):Play()
    TweenService:Create(face, TweenInfo.new(0.2), {
        Size = UDim2.new(2.128, 0, 3.081, 0),
        Position = UDim2.new(-0.586, 0, -1.251, 0)
    }):Play()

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

    task.wait(0.5)
    TweenService:Create(static, TweenInfo.new(0.5), { BackgroundTransparency = 1, ImageTransparency = 1 }):Play()
    TweenService:Create(face, TweenInfo.new(0.5), { ImageTransparency = 1 }):Play()

    task.wait(1)
    running = false
    if scream then scream:Destroy() end
    if modelInstance then modelInstance:Destroy() end
    jsGui:Destroy()
end

-- 3. Line-of-Sight Check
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

-- 4. Single Rebound Pass (Spawns ahead and moves backwards to Room 0)
local function runReboundPass()
    local latestRoomVal = ReplicatedStorage.GameData.LatestRoom.Value
    local startRoom = workspace.CurrentRooms:FindFirstChild(tostring(latestRoomVal + 1)) or workspace.CurrentRooms:FindFirstChild(tostring(latestRoomVal))
    if not startRoom or not startRoom:FindFirstChild("RoomExit") then return end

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

    -- Kill & Camera Shake Loop
    task.spawn(function()
        while active and reboundPart.Parent do
            task.wait(0.2)
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local dist = (reboundPart.Position - char.HumanoidRootPart.Position).Magnitude
                if dist  0 do
        ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        task.wait(2)
        reboundsLeft -= 1
        runReboundPass()
    end
end

-- Execute immediately
spawnRebound()
