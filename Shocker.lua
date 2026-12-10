local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

local achievementAwarded = false

-- Helper: Checks if Shocker's BasePart is visible inside the player's screen viewport
local function IsOnScreen(part)
    local _, onScreen = workspace.CurrentCamera:WorldToViewportPoint(part.Position)
    return onScreen
end

-- Main Shocker Spawn Sequence (v404 - v418)
local function SpawnShocker(shockerTemplate)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if not hrp or not hum then return end

    -- 1. Clone Shocker & place it 5 to 20 studs directly in front of the player
    local shockerModel = shockerTemplate:Clone()
    shockerModel.Parent = workspace
    local corePart = shockerModel:FindFirstChildWhichIsA("BasePart")
    if not corePart then return end

    local spawnDistance = math.random(5, 20)
    corePart.CFrame = hrp.CFrame * CFrame.new(0, 0, -spawnDistance)
    corePart.PlaySound:Play()

    local timeExpired = false
    local shockedPlayer = false

    -- 2. Grace Period Timer (Gives you 2 seconds to look away)
    task.delay(2, function()
        if corePart.Parent and IsOnScreen(corePart) then
            shockedPlayer = true
        end
        timeExpired = true
    end)

    -- 3. Wait until either 2 seconds pass OR the player looks away
    while corePart.Parent and not timeExpired and not shockedPlayer do
        task.wait()
        if not IsOnScreen(corePart) then
            -- Player looked away in time!
            break
        end
    end

    -- 4. Outcome A: Player stared at it for 2 full seconds (Attack & Stun)
    if shockedPlayer then
        -- Freeze player movement while stunned
        local stunLoop = task.spawn(function()
            while corePart.Parent do
                task.wait()
                local currentHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
                if currentHum then
                    currentHum.WalkSpeed = 0
                end
            end
        end)

        -- Lunge at the player & scream
        if corePart:FindFirstChild("HORROR SCREAM 15") then
            corePart["HORROR SCREAM 15"]:Play()
        end

        local lungeTween = TweenService:Create(
            corePart,
            TweenInfo.new(0.4, Enum.EasingStyle.Circular, Enum.EasingDirection.In),
            { CFrame = hrp.CFrame }
        )
        lungeTween:Play()
        task.wait(0.4)

        -- Deal 30 damage & shake screen
        hum:TakeDamage(30)
        camShake:Shake(CameraShaker.Presets.Explosion)

        if hum.Health <= 0 then
            ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = "Shocker"
            firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
                "You died to who you call Shocker..",
                "Dont look at it or it stuns you!"
            }, "Blue")
        end

        -- Sink into the floor & fade audio
        TweenService:Create(
            corePart,
            TweenInfo.new(0.8, Enum.EasingStyle.Circular, Enum.EasingDirection.In),
            { CFrame = corePart.CFrame + Vector3.new(0, -10, 0) }
        ):Play()

        TweenService:Create(
            corePart.PlaySound,
            TweenInfo.new(0.8, Enum.EasingStyle.Circular, Enum.EasingDirection.In),
            { Volume = 0 }
        ):Play()

        task.wait(1)
        task.cancel(stunLoop)
        hum.WalkSpeed = 12 -- Restore Hardcore base WalkSpeed
        corePart:Destroy()
        shockerModel:Destroy()

    -- 5. Outcome B: Player looked away safely (Despawn & Unlock Badge)
    else
        if not achievementAwarded then
            achievementAwarded = true
            getgenv().Title = "Shocking Experience"
            getgenv().Description = "Look at me."
            getgenv().Reason = "Encounter Shocker."
            getgenv().BadgeId = 17857830685
            getgenv().Category = 10
            -- AchievementUnlock call goes here
        end

        TweenService:Create(
            corePart,
            TweenInfo.new(0.8, Enum.EasingStyle.Circular, Enum.EasingDirection.In),
            { CFrame = corePart.CFrame + Vector3.new(0, -20, 0) }
        ):Play()

        TweenService:Create(
            corePart.PlaySound,
            TweenInfo.new(0.8, Enum.EasingStyle.Circular, Enum.EasingDirection.In),
            { Volume = 0 }
        ):Play()

        task.wait(1)
        corePart:Destroy()
        shockerModel:Destroy()
    end
end
