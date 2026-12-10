local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

local achievementAwarded = false

-- Line-of-sight raycast check (50 stud range)
local function CanSeePlayer(entityPart, range)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end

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

-- Jumpscare & Camera Lock Rig (v367)
local function TriggerRipperJumpscare(ripperModel, killSoundTemplate)
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local char = LocalPlayer.Character
    if not char then return end

    -- Static overlay GUI
    local noiseGui = Instance.new("ScreenGui")
    noiseGui.Name = "Noise"
    noiseGui.IgnoreGuiInset = true
    noiseGui.Parent = playerGui

    local noiseImage = Instance.new("ImageLabel")
    noiseImage.Parent = noiseGui
    noiseImage.BackgroundTransparency = 1
    noiseImage.Size = UDim2.new(1, 0, 1, 0)
    noiseImage.Image = "rbxassetid://236542974"
    noiseImage.ImageTransparency = 1

    -- Clone Ripper part for jumpscare close-up & freeze its particles
    local jsPart = ripperModel.Ripe:Clone()
    jsPart.Parent = workspace
    jsPart.Position = ripperModel.Ripe.Position
    if jsPart:FindFirstChild("ripe") and jsPart.ripe:FindFirstChild("ParticleEmitter") then
        jsPart.ripe.ParticleEmitter.Texture = "rbxassetid://11816152645"
    end

    for _, desc in pairs(jsPart:GetDescendants()) do
        if desc:IsA("ParticleEmitter") then
            task.spawn(function()
                desc.Rate = 9999
                task.wait(0.25)
                desc.TimeScale = 0
            end)
        elseif desc:IsA("Sound") then
            desc.Volume = 0
        end
    end

    ripperModel:Destroy()

    -- Jumpscare Audio
    local roarSound = Instance.new("Sound", workspace)
    roarSound.SoundId = "rbxassetid://372770465"
    roarSound.Volume = 0
    roarSound.Pitch = 0.7

    local jumpscareScream = killSoundTemplate:Clone()
    jumpscareScream.Parent = workspace
    jumpscareScream.Volume = 3
    jumpscareScream.Pitch = 1
    jumpscareScream:Play()

    -- Create invisible camera anchor part ("pants pooper" in original script)
    local camPart = Instance.new("Part", workspace)
    camPart.Transparency = 1
    camPart.CanCollide = false
    camPart.CanTouch = false
    camPart.Anchored = true
    camPart.Name = "pants pooper"
    camPart.CFrame = workspace.CurrentCamera.CFrame

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.Anchored = true end

    workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable

    -- Lock camera to camPart & cycle static frames
    local staticTextures = { "236542974", "236777652" }
    local camConn = RunService.RenderStepped:Connect(function()
        if camPart.Parent then
            workspace.CurrentCamera.CFrame = camPart.CFrame
            noiseImage.Image = "rbxassetid://" .. staticTextures[math.random(1, #staticTextures)]
        end
    end)

    -- Snap camera toward Ripper
    local lookTween = TweenService:Create(
        camPart,
        TweenInfo.new(0.4, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
        { CFrame = CFrame.lookAt(camPart.Position, jsPart.Position) }
    )
    lookTween:Play()
    lookTween.Completed:Wait()

    task.wait(1)

    -- Fade in static & roar
    TweenService:Create(noiseImage, TweenInfo.new(0.3), { ImageTransparency = 0 }):Play()
    roarSound:Play()
    TweenService:Create(roarSound, TweenInfo.new(0.3), { Volume = 10 }):Play()

    task.wait(2)

    -- Fade out & execute player
    TweenService:Create(noiseImage, TweenInfo.new(0.5), { ImageTransparency = 1 }):Play()
    TweenService:Create(roarSound, TweenInfo.new(0.5), { Volume = 0 }):Play()

    camConn:Disconnect()
    workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    if hrp then hrp.Anchored = false end
    jsPart.Anchored = false
    jsPart.CanCollide = false

    local hum = char:FindFirstChildWhichIsA("Humanoid")
    if hum then hum:TakeDamage(100) end

    ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = "Ripper"
    firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
        "You died to who you call Ripper...",
        "You can tell his presence by the lights and his scream.",
        "Hide when he does this!"
    }, "Blue")

    Debris:AddItem(camPart, 1)
    Debris:AddItem(jsPart, 2)
    Debris:AddItem(noiseGui, 2)
    Debris:AddItem(roarSound, 2)
end

-- Main Ripper Spawn & Pathing Sequence (v350)
local function SpawnRipper(ripperTemplate, jumpscareSoundTemplate)
    if workspace:FindFirstChild("SeekMovingNewClone") or workspace.CurrentRooms:FindFirstChild("50") then
        return
    end

    local heightOffset = Vector3.new(0, 5, 0)
    local redColor = Color3.new(1, 0, 0.133333)
    local lightTweenInfo = TweenInfo.new(3)

    -- 1. Earthquake Shake & Turn All Lights Red
    camShake:Shake(CameraShaker.Presets.Earthquake)
    for _, obj in pairs(workspace.CurrentRooms:GetDescendants()) do
        if obj:IsA("Light") then
            TweenService:Create(obj, lightTweenInfo, { Color = redColor }):Play()
            if obj.Parent and obj.Parent.Name == "LightFixture" then
                TweenService:Create(obj.Parent, lightTweenInfo, { Color = redColor }):Play()
            end
        end
    end

    -- 2. Clone Ripper & Play Spawn Scream
    local entity = ripperTemplate:Clone()
    entity.Parent = workspace
    local corePart = entity.Ripe
    corePart.Ambush.Volume = 0

    local spawnScream = corePart.Spawn:Clone()
    spawnScream.Parent = workspace
    spawnScream.TimePosition = 0
    spawnScream.Volume = 6
    spawnScream:Play()
    Debris:AddItem(spawnScream, 10)

    local killedPlayer = false

    -- 3. Kill & Proximity Shake Detection Loop
    task.spawn(function()
        while entity.Parent and not killedPlayer do
            task.wait(0.2)
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local dist = (corePart.Position - char.HumanoidRootPart.Position).Magnitude

                -- Heavy proximity shake within 50 studs
                if dist  LatestRoom)
    for roomNum = 1, ReplicatedStorage.GameData.LatestRoom.Value do
        local room = workspace.CurrentRooms:FindFirstChild(tostring(roomNum))
        if room and not killedPlayer then
            local nodesFolder = room:FindFirstChild("PathfindNodes")
            if nodesFolder then
                local nodeCount = #nodesFolder:GetChildren()
                for n = 1, nodeCount do
                    local node = nodesFolder:FindFirstChild(tostring(n))
                    if node then
                        local dist = (corePart.Position - node.Position).Magnitude
                        local moveTween = TweenService:Create(
                            corePart,
                            TweenInfo.new(dist / 65, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                            { CFrame = node.CFrame + heightOffset }
                        )
                        moveTween:Play()
                        moveTween.Completed:Wait()
                    end
                end
            elseif room:FindFirstChild("RoomExit") then
                local dist = (corePart.Position - room.RoomExit.Position).Magnitude
                local moveTween = TweenService:Create(
                    corePart,
                    TweenInfo.new(dist / 65, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                    { CFrame = room.RoomExit.CFrame + heightOffset }
                )
                moveTween:Play()
                moveTween.Completed:Wait()
            end
        end
    end

    -- 6. Slam Open Latest Door & Despawn Explosion
    if not killedPlayer and entity.Parent then
        local latestRoom = workspace.CurrentRooms[ReplicatedStorage.GameData.LatestRoom.Value]

    -- 7. Execute his achievement
--load giver
local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()
-- give achievement
achievementGiver({
    Title = "Torn apart",
    Desc = "Don't leave to early...",
    Reason = "Encounter ripper",
    Image = "rbxassetid://2129409220"
})
