local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

-- Helper: Gets the room ahead of the latest opened door
local function GetLastRoom()
    return workspace.CurrentRooms[ReplicatedStorage.GameData.LatestRoom.Value + 1]
end

-- Helper: Line-of-sight raycast check (50 stud range)
local function CanSeePlayer(entityPart, range)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end
    
    -- Abort check during Seek or Room 50
    if workspace:FindFirstChild("SeekMovingNewClone") or workspace.CurrentRooms:FindFirstChild("50") then
        return false
    end

    local origin = entityPart.Position
    local direction = (char.HumanoidRootPart.Position - origin).Unit * range
    local ray = Ray.new(origin, direction)
    local hitPart = workspace:FindPartOnRay(ray, entityPart)

    if hitPart and hitPart:IsDescendantOf(char) then
        return true
    end
    return false
end

-- Jumpscare + Death Sequence
local function TriggerReboundJumpscare(entityModel, movingSound, murderSound)
    movingSound:Stop()

    local gui = Instance.new("ScreenGui")
    gui.Name = "ReboundJs"
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local static = Instance.new("ImageLabel")
    static.Name = "Static"
    static.Parent = gui
    static.BackgroundColor3 = Color3.fromRGB(0, 63, 139)
    static.BackgroundTransparency = 1
    static.Size = UDim2.new(1, 0, 1, 0)
    static.Image = "rbxassetid://236543215"
    static.ImageColor3 = Color3.fromRGB(0, 255, 255)
    static.ImageTransparency = 1

    local face = Instance.new("ImageLabel")
    face.Name = "Rebound"
    face.Parent = gui
    face.BackgroundTransparency = 1
    face.Position = UDim2.new(0.4866, 0, 0.4793, 0)
    face.Size = UDim2.new(0.0267, 0, 0.0387, 0)
    face.Image = "rbxassetid://10914800940"

    -- Flashing static loop
    task.spawn(function()
        while gui.Parent do
            static.Image = "rbxassetid://236543215"
            static.Rotation = 0
            task.wait(0.002)
            static.Rotation = 180
            task.wait(0.002)
            static.Image = "rbxassetid://236777652"
            static.Rotation = 0
            task.wait(0.002)
            static.Rotation = 180
            task.wait(0.002)
        end
    end)

    -- Tween Jumpscare & Kill
    local jsSound = murderSound:Clone()
    jsSound.Parent = workspace
    jsSound.Volume = 2
    jsSound:Play()

    TweenService:Create(static, TweenInfo.new(0.2), { BackgroundTransparency = 0, ImageTransparency = 0.8 }):Play()
    TweenService:Create(face, TweenInfo.new(0.2), {
        Size = UDim2.new(2.128, 0, 3.081, 0),
        Position = UDim2.new(-0.586, 0, -1.251, 0)
    }):Play()

    task.delay(0.3, function()
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then
            hum:TakeDamage(100)
        end
        ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = "Rebound"
        firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
            "You died to who you call Rebound...",
            "He makes his presence known and keeps coming back...",
            "Hide when this happens!"
        }, "Blue")
    end)

    task.wait(0.5)
    TweenService:Create(static, TweenInfo.new(0.5), { BackgroundTransparency = 1, ImageTransparency = 1 }):Play()
    TweenService:Create(face, TweenInfo.new(0.5), { ImageTransparency = 1 }):Play()
    task.wait(1)
    jsSound:Destroy()
    gui:Destroy()
end

-- Single Pass Movement Function (v303)
local function RunReboundPass(reboundTemplate, movingSoundTemplate, murderSoundTemplate)
    local heightOffset = Vector3.new(0, 0.6, 0)
    local entity = reboundTemplate:Clone()
    entity.Parent = workspace
    local corePart = entity.Rebound
    corePart.CanCollide = false
    corePart.Anchored = true

    task.wait(4)

    -- Abort if Seek or Room 50 started during delay
    if workspace:FindFirstChild("SeekMovingNewClone") or workspace.CurrentRooms:FindFirstChild("50") then
        entity:Destroy()
        return
    end

    local moveSound = movingSoundTemplate:Clone()
    moveSound.Parent = corePart
    moveSound.Volume = 9
    moveSound:Play()

    -- Spawn at the exit of the room ahead of the player
    local startRoom = GetLastRoom()
    if startRoom and startRoom:FindFirstChild("RoomExit") then
        corePart.CFrame = startRoom.RoomExit.CFrame + heightOffset
    end

    task.wait(1)

    local killedPlayer = false

    -- Kill & Camera Shake Detection Loop
    task.spawn(function()
        while entity.Parent and not killedPlayer do
            task.wait(0.1) -- Original had wait(0.5), 0.1 is more responsive
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local dist = (corePart.Position - char.HumanoidRootPart.Position).Magnitude

                -- Proximity Camera Shake (within 50 studs)
                if dist  0 do
        if workspace:FindFirstChild("SeekMovingNewClone") or workspace.CurrentRooms:FindFirstChild("50") then
            break
        end

        ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        task.wait(2)
        RunReboundPass(reboundModel, moveSound, murderSound)
        reboundsLeft -= 1
    end
end
