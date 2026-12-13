local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")
local Camera = Workspace.CurrentCamera

local function SpawnEntity()
    local objects = game:GetObjects("rbxassetid://82454626074316")
    local entity = objects[1]
    if not entity then return end

    entity.Name = "Daze"
    local primary = entity:FindFirstChild("HumanoidRootPart") or entity:FindFirstChildWhichIsA("BasePart")
    entity.PrimaryPart = primary

    -- Spawn slightly in front of the player
    entity:SetPrimaryPartCFrame(RootPart.CFrame * CFrame.new(0, 0, -15))
    entity.Parent = Workspace

    -- Fix collision and mute non-entity sounds
    for _, descendant in ipairs(entity:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant.CanCollide = false
            descendant.Anchored = true
        elseif descendant:IsA("Sound") then
            if descendant.Parent and descendant.Parent.Name ~= "OOGA BOOGAAAA" then
                descendant.Volume = 0
            end
        end
    end

    local headPart = entity:WaitForChild("OOGA BOOGAAAA")
    local jumpscareSound = headPart:WaitForChild("jumpscare")
    jumpscareSound.Volume = 2

    local spawnTime = tick()
    local attacked = false

    -- Monitor player look direction for 4 seconds
    while tick() - spawnTime = 0.7 then
            attacked = true
            jumpscareSound:Play()
            Humanoid:TakeDamage(30)

            -- Camera Shake
            local cameraShakerModule = ReplicatedStorage:FindFirstChild("CameraShaker")
            if cameraShakerModule then
                local CameraShaker = require(cameraShakerModule)
                local shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCFrame)
                    Camera.CFrame = Camera.CFrame * shakeCFrame
                end)
                shaker:Start()
                shaker:ShakeOnce(15, 6, 0.1, 2)
            end

            -- Red Screen Flash Effect
            local colorEffect = Lighting:FindFirstChild("ScreenColorEffect")
            if not colorEffect then
                colorEffect = Instance.new("ColorCorrectionEffect")
                colorEffect.Name = "ScreenColorEffect"
                colorEffect.Parent = Lighting
            end

            local tweenIn = TweenService:Create(colorEffect, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                TintColor = Color3.fromRGB(255, 50, 0),
                Contrast = 0.2,
                Brightness = 0
            })
            tweenIn:Play()
            tweenIn.Completed:Connect(function()
                task.delay(1, function()
                    local tweenOut = TweenService:Create(colorEffect, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                        TintColor = Color3.fromRGB(255, 255, 255),
                        Contrast = 0,
                        Brightness = 0
                    })
                    tweenOut:Play()
                end)
            end)

            -- Rush toward the player
            while (headPart.Position - RootPart.Position).Magnitude > 2 do
                local step = (RootPart.Position - headPart.Position).Unit * 5
                local nextPos = Vector3.new(headPart.Position.X + step.X, RootPart.Position.Y, headPart.Position.Z + step.Z)
                entity:SetPrimaryPartCFrame(CFrame.new(nextPos, RootPart.Position))
                task.wait(0.01)
            end

            -- Handle Death Cause & Guiding Light Hint
            if Humanoid.Health <= 0 then
                local stats = ReplicatedStorage:FindFirstChild("GameStats")
                local playerStats = stats and stats:FindFirstChild("Player_" .. LocalPlayer.Name)
                if playerStats and playerStats:FindFirstChild("Total") then
                    playerStats.Total.DeathCause.Value = "Daze"
                end

                local remotes = ReplicatedStorage:FindFirstChild("RemotesFolder")
                if remotes and remotes:FindFirstChild("DeathHint") and firesignal then
                    firesignal(remotes.DeathHint.OnClientEvent, {
                        "You died to Shocker",
                        "Don't look at it or it stuns you!"
                    }, "Blue")
                end
            end

            break
        end
    end

    -- Despawn animation (sink into the floor)
    local sinkStart = tick()
    while tick() - sinkStart < 2 do
        if not entity or not entity.Parent then break end
        entity:SetPrimaryPartCFrame(entity:GetPrimaryPartCFrame()_*_CFrame.new(0,_-0.5,_0))
        task.wait(0.01)
    end

    if entity and entity.Parent then
        entity:Destroy()
    end

    -- Grant Custom Achievement using the updated init.luau link
    if not LocalPlayer:GetAttribute("GotStayTunedAchievement") then
        LocalPlayer:SetAttribute("GotStayTunedAchievement", true)
        local success, CustomAchievements = pcall(function()
            return loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()
        end)

        if success and CustomAchievements then
            CustomAchievements:Grant({
                Identifier = "StayTunedAchievement",
                Title = "Shocking experience",
                Desc = "Look at me.",
                Reason = "Encounter Shocker.",
                Image = "rbxassetid://17857830685"
            }, {
                CheckOwned = false,
                Remember = false
            })
        end
    end
end

SpawnEntity()
