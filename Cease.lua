local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

-- Helper: Line-of-sight raycast check (50 stud range)
local function CanSeePlayer(entityPart, range)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end

    local origin = entityPart.Position
    local direction = (char.HumanoidRootPart.Position - origin).Unit * range
    local ray = Ray.new(origin, direction)
    local hitPart = workspace:FindPartOnRay(ray, entityPart)

    if hitPart and hitPart:IsDescendantOf(char) then
        return true
    end
    return false
end

-- Main Cease Spawn & Movement Sequence (v419 - v454)
local function SpawnCease(ceaseTemplate)
    -- Abort during Seek or Room 50
    if workspace:FindFirstChild("SeekMovingNewClone") or workspace.CurrentRooms:FindFirstChild("50") then
        return
    end

    local heightOffset = Vector3.new(0, 3, 0)
    local lightTweenInfo = TweenInfo.new(0.5)
    local blueColor = Color3.new(0.454902, 0.529412, 1)

    -- 1. Earthquake Shake & Turn All Lights Blue (Restores after 5 seconds)
    camShake:Shake(CameraShaker.Presets.Earthquake)
    for _, obj in pairs(workspace.CurrentRooms:GetDescendants()) do
        if obj:IsA("Light") then
            local originalColor = obj.Color
            TweenService:Create(obj, lightTweenInfo, { Color = blueColor }):Play()
            task.delay(5, function()
                if obj.Parent then
                    TweenService:Create(obj, lightTweenInfo, { Color = originalColor }):Play()
                end
            end)

            if obj.Parent and obj.Parent.Name == "LightFixture" then
                local neon = obj.Parent:FindFirstChild("Neon")
                if neon then
                    local origNeon = neon.Color
                    TweenService:Create(neon, lightTweenInfo, { Color = blueColor }):Play()
                    task.delay(5, function()
                        if neon.Parent then
                            TweenService:Create(neon, lightTweenInfo, { Color = origNeon }):Play()
                        end
                    end)
                end
            end
        end
    end

    -- 2. Clone Cease & Start Audio (Pitched-down Rush sound + Silence ambience)
    local ceaseModel = ceaseTemplate:Clone()
    ceaseModel.Parent = workspace
    local corePart = ceaseModel:FindFirstChildWhichIsA("BasePart")
    if not corePart then return end

    corePart.Anchored = true
    corePart.CanCollide = false
    corePart.Rush.Volume = 10
    corePart.Rush.RollOffMinDistance = 2
    corePart.Rush.RollOffMaxDistance = 150
    corePart.Rush.Pitch = 0.1
    corePart.Silence:Play()
    corePart.Rush:Play()
    TweenService:Create(corePart.Rush, TweenInfo.new(0.5), { Volume = 0.8 }):Play()

    local killedPlayer = false

    -- 3. Kill & Camera Shake Detection Loop (Starts after 3-second grace delay)
    task.spawn(function()
        task.wait(3)
        while corePart.Parent and not killedPlayer do
            task.wait(0.2)
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildWhichIsA("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")

            if hum and hrp then
                local dist = (corePart.Position - hrp.Position).Magnitude

                -- Proximity shake within 50 studs
                if dist < 50 then
                    camShake:ShakeOnce(6, 66, 0, 2, 1, 6)
                end

                -- Kill condition: Moving (MoveDirection ~= 0) OR Hiding in a closet, within line of sight
                local isMoving = hum.MoveDirection ~= Vector3.new(0, 0, 0)
                local isHiding = char:GetAttribute("Hiding") == true

                if (isMoving or isHiding) and dist <= 50 and CanSeePlayer(corePart, 50) then
                    killedPlayer = true
                    corePart.Rush:Stop()
                    hum:TakeDamage(100)

                    ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = "Cease"
                    firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
                        "You died to who you call Cease...",
                        "Its tactic is appearing after rush...",
                        "It sees through movement and can see anyone in wardrobes."
                    }, "Blue")
                    break
                end
            end
        end
    end)

    -- 4. Forward Nodes Movement (Rooms 1 -> LatestRoom)
    local latestRoomNum = ReplicatedStorage.GameData.LatestRoom.Value
    for roomNum = 1, latestRoomNum do
        local room = workspace.CurrentRooms:FindFirstChild(tostring(roomNum))
        if room and not killedPlayer then
            local nodesFolder = room:FindFirstChild("Nodes")
            if nodesFolder then
                local nodeCount = #nodesFolder:GetChildren()
                for n = 1, nodeCount do
                    local node = nodesFolder:FindFirstChild(tostring(n))
                    if node then
                        local dist = (corePart.Position - node.Position).Magnitude
                        local moveTween = TweenService:Create(
                            corePart,
                            TweenInfo.new(dist / 60, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                            { CFrame = node.CFrame + heightOffset }
                        )
                        moveTween:Play()
                        moveTween.Completed:Wait()
                    end
                end
            end

            -- Slam open the door on the final room
            if roomNum == latestRoomNum and room:FindFirstChild("Door") then
                room.Door.ClientOpen:FireServer()
            end
        end
    end

    -- 5. Cleanup
    corePart.Anchored = false
    corePart.CanCollide = false
    task.wait(2)
    corePart:Destroy()
    ceaseModel:Destroy()
end

-- 6. Rush Hook Trigger (Spawns 10 seconds after RushMoving despawns)
local rushCycle = 0
local spawnPattern = { false, true, false, true } -- Alternates whether Rush triggers Cease

workspace.DescendantRemoving:Connect(function(desc)
    if desc.Name == "RushMoving" then
        rushCycle += 1
        if rushCycle > #spawnPattern then
            rushCycle = 1
        end

        if spawnPattern[rushCycle] == true then
            task.wait(10)
            pcall(SpawnCease, ReplicatedStorage.CeaseModel) -- Pass your loaded Cease asset here
        end
    end
end)
