-- =========================================================================
-- COMPLETE STANDALONE COWER (A-90) SCRIPT (Extracted from DOORS Hardcore)
-- Hijacks DOORS' native A-90 UI/Audio with custom Cower textures, 70 DMG,
-- 20-second static aftermath, audio muffling, & Guiding Light Death Hint
-- =========================================================================

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

local function spawnCowerA90()
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
    local MainUI = PlayerGui:WaitForChild("MainUI")
    local JumpscareA90 = MainUI.Jumpscare.Jumpscare_A90
    local A90Module = MainUI.Initiator.Main_Game.RemoteListener.Modules.A90

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if not hum or hum.Health <= 0 then return end

    -- 1. Mute main audio & swap in Cower's custom face textures
    SoundService.Main.Volume = 0
    JumpscareA90.Face.Image = "rbxassetid://18832945052"
    JumpscareA90.FaceAngry.Image = "rbxassetid://18832934306"

    A90Module.Spawn.SoundGroup = nil
    A90Module.Hit.SoundGroup = nil
    A90Module.Spawn:Play()

    -- 2. Initial random screen appearance
    JumpscareA90.BackgroundTransparency = 1
    JumpscareA90.Face.Visible = true
    JumpscareA90.FaceAngry.Visible = false
    JumpscareA90.Static.Visible = true
    JumpscareA90.Static2.Visible = true
    JumpscareA90.Static.ImageTransparency = 1
    JumpscareA90.Static2.ImageTransparency = 1
    JumpscareA90.Face.ImageColor3 = Color3.new(0, 0, 0)

    local rng = Random.new()
    JumpscareA90.Face.Rotation = rng:NextNumber(-5, 5)
    JumpscareA90.Face.Position = UDim2.new(rng:NextNumber(10, 90) / 100, 0, rng:NextNumber(10, 90) / 100, 0)
    JumpscareA90.Visible = true

    task.wait(0.03)
    JumpscareA90.Face.ImageColor3 = Color3.new(1, 1, 1)
    task.wait(0.28)

    -- 3. Center face & display Stop Sign
    JumpscareA90.BackgroundTransparency = 0
    JumpscareA90.Face.Rotation = 0
    JumpscareA90.Face.Position = UDim2.new(0.5, 0, 0.49, 0)
    task.wait(0.03)

    JumpscareA90.StopIcon.Visible = true
    JumpscareA90.BackgroundColor3 = Color3.new(0, 0, 0)
    JumpscareA90.BackgroundTransparency = 1
    JumpscareA90.Static.ImageTransparency = 0.8
    JumpscareA90.Static2.ImageTransparency = 0.8

    -- 4. Movement & Camera Detection Window
    local didMove = false
    local checking = true
    local initialLookVector = workspace.CurrentCamera.CFrame.LookVector
    local shakeIntensity = 0

    task.delay(0.2, function()
        JumpscareA90.StopIcon.Visible = false

        while checking do
            local colorFlash = math.random(0, 1)
            shakeIntensity += 15
            task.wait(0.03)

            -- Randomize static overlays
            JumpscareA90.Static.Position = UDim2.new(math.random(0, 100) / 100, 0, math.random(0, 100) / 100, 0)
            JumpscareA90.Static.Rotation = math.random(0, 1) * 180
            JumpscareA90.Static2.Position = UDim2.new(math.random(0, 100) / 100, 0, math.random(0, 100) / 100, 0)
            JumpscareA90.Static2.Rotation = math.random(0, 1) * 180

            -- Jitter angry face
            local offsetX = rng:NextNumber(-(100 + shakeIntensity * 0.5), 100 + shakeIntensity * 0.5)
            local offsetY = rng:NextNumber(-(100 + shakeIntensity * 0.5), 100 + shakeIntensity * 0.5)
            JumpscareA90.FaceAngry.Position = UDim2.new(0.5 + offsetX / 50000, 0, 0.49 + offsetY / 50000, 0)
            JumpscareA90.FaceAngry.Rotation = rng:NextNumber(-1, 1) * (shakeIntensity * 0.0015)
            JumpscareA90.FaceAngry.ImageColor3 = Color3.new(1, colorFlash, colorFlash)

            -- Check if player moved character or rotated camera (> 0.4 threshold)
            if (initialLookVector - workspace.CurrentCamera.CFrame.LookVector).Magnitude > 0.4 then
                didMove = true
            end
            if hum.MoveDirection.Magnitude > 0.4 then
                didMove = true
            end
        end
    end)

    -- Brief red flash before closing check window
    task.wait(0.3)
    JumpscareA90.BackgroundColor3 = Color3.new(0, 0, 0)
    JumpscareA90.BackgroundTransparency = 0
    JumpscareA90.Static.ImageTransparency = 0
    JumpscareA90.Static2.ImageTransparency = 0.5
    task.wait(0.03)
    JumpscareA90.Face.ImageColor3 = Color3.new(1, 0, 0)
    task.wait(0.03)
    JumpscareA90.Visible = false
    task.wait(0.08)

    checking = false

    -- 5. Punish if player moved, otherwise let them survive
    if didMove then
        JumpscareA90.Visible = true
        A90Module.Hit:Play()
        task.wait(0.03)
        JumpscareA90.Face.ImageColor3 = Color3.new(1, 1, 1)
        task.wait(0.03)

        JumpscareA90.BackgroundTransparency = 0
        JumpscareA90.Static.ImageTransparency = 0
        JumpscareA90.Static2.ImageTransparency = 0.5
        task.wait(0.067)

        JumpscareA90.FaceAngry.Size = UDim2.new(0.8, 0, 0.8, 0)
        JumpscareA90.FaceAngry.Rotation = 0
        JumpscareA90.FaceAngry.ImageTransparency = 0
        JumpscareA90.FaceAngry.ImageColor3 = Color3.new(1, 0, 0)
        JumpscareA90.FaceAngry.Visible = true
        task.wait(0.067)

        JumpscareA90.FaceAngry.ImageColor3 = Color3.new(1, 1, 1)
        JumpscareA90.Face.Visible = false
        task.wait(0.75)

        -- Deal 70 Damage & set Guiding Light Death Hint
        hum.Health = hum.Health - 70
        pcall(function()
            ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = "Cower"
            firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
                "You died to an entity called Cower...",
                "Its the same as A-90...",
                "React Fast and Dont Move a Muscle!",
            }, "Blue")
        end)

        task.wait(0.1)
        JumpscareA90.FaceAngry.Visible = false
        JumpscareA90.BackgroundColor3 = Color3.new(1, 1, 1)
        JumpscareA90.Static.ImageTransparency = 1
        JumpscareA90.Static2.ImageTransparency = 1
        task.wait(0.067)
        JumpscareA90.BackgroundColor3 = Color3.new(1, 0, 0)
        task.wait(0.067)
        JumpscareA90.BackgroundColor3 = Color3.new(0, 0, 0)
        task.wait(0.067)

        camShake:ShakeOnce(25, 8, 0, 4)
        task.wait(0.03)

        A90Module.Spawn:Stop()
        JumpscareA90.BackgroundTransparency = 1
        JumpscareA90.Static.ImageTransparency = 0.5
        JumpscareA90.Static2.ImageTransparency = 0.5

        TweenService:Create(JumpscareA90.Static, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1 }):Play()
        TweenService:Create(JumpscareA90.Static2, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1 }):Play()

        local endScale = rng:NextNumber(2, 3)
        JumpscareA90.FaceAngry.Rotation = rng:NextNumber(-3, 3)
        JumpscareA90.FaceAngry.Visible = true
        JumpscareA90.FaceAngry.ImageColor3 = Color3.new(1, 0, 0)
        JumpscareA90.FaceAngry.Size = UDim2.new(endScale, 0, endScale, 0)
        TweenService:Create(JumpscareA90.FaceAngry, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1 }):Play()

        -- Muffle audio & recover over time
        SoundService.Main.Volume = 0
        local eq = SoundService.Main:FindFirstChildOfClass("EqualizerSoundEffect")
        if eq then
            eq.Enabled = true
            eq.HighGain = -50
            eq.LowGain = 10
            eq.MidGain = -50
            TweenService:Create(eq, TweenInfo.new(5, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
                LowGain = 0,
                HighGain = 0,
                MidGain = 0
            }):Play()
        end
        TweenService:Create(SoundService.Main, TweenInfo.new(5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Volume = 1 }):Play()

        -- 20-second lingering static aftermath
        local aftermathRunning = true
        task.spawn(function()
            while aftermathRunning do
                task.wait()
                JumpscareA90.Static.Position = UDim2.new(rng:NextNumber(0, 100.1) / 100, 0, rng:NextNumber(0, 100.1) / 100, 0)
                JumpscareA90.Static.Rotation = math.random(0, 1) * 180
                JumpscareA90.Static2.Position = UDim2.new(rng:NextNumber(0, 100.1) / 100, 0, rng:NextNumber(0, 100.1) / 100, 0)
                JumpscareA90.Static2.Rotation = math.random(0, 1) * 180
            end
        end)

        task.delay(20, function()
            aftermathRunning = false
            JumpscareA90.Visible = false
            JumpscareA90.BackgroundTransparency = 0
            JumpscareA90.Static.ImageTransparency = 1
            JumpscareA90.Static2.ImageTransparency = 1
        end)
    else
        -- Player stayed still and survived
        A90Module.Spawn:Stop()
        JumpscareA90.BackgroundTransparency = 1
        JumpscareA90.Visible = false
        camShake:ShakeOnce(5, 10, 0.1, 1)
        SoundService.Main.Volume = 1
    end
end

-- Execute immediately
spawnCowerA90()
