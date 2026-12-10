local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local CameraShaker = require(ReplicatedStorage:WaitForChild("CameraShaker"))
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
    workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * shakeCf
end)
camShake:Start()

-- Helper: Checks if the player is holding a lit Lighter
local function HasLitLighter(char)
    if not char then return false end
    local lighter = char:FindFirstChild("Lighter")
    if lighter and lighter:FindFirstChild("EffectsHolder") then
        local attach = lighter.EffectsHolder:FindFirstChild("AttachOn")
        local flame = attach and attach:FindFirstChildWhichIsA("ParticleEmitter")
        if flame and flame.Enabled == true then
            return true
        end
    end
    return false
end

-- Main Frostbite Encounter (v490 - v520)
local function SpawnFrostbite(frostbiteTemplate)
    -- Wait for a new door to open, then abort if Seek or Room 50 is active
    ReplicatedStorage.GameData.LatestRoom:GetPropertyChangedSignal("Value"):Wait()

    if workspace:FindFirstChild("SeekMovingNewClone") or workspace.CurrentRooms:FindFirstChild("50") then
        return
    end

    task.wait(0.01)
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

    -- 1. Clone Frostbite & position it at the center node of the latest room
    local latestRoomNum = ReplicatedStorage.GameData.LatestRoom.Value
    local currentRoom = workspace.CurrentRooms[tostring(latestRoomNum)]
    local nodes = currentRoom.Nodes:GetChildren()
    local midIndex = math.max(math.floor(#nodes / 2), 1)

    local entity = frostbiteTemplate:Clone()
    entity.Parent = workspace
    local corePart = entity.FrostyNew
    corePart.CFrame = nodes[midIndex].CFrame + Vector3.new(0, 11, 0)

    -- 2. Prepare Freezing ColorCorrection & Initial Rumble
    local cc = Instance.new("ColorCorrectionEffect", Lighting)
    cc.TintColor = Color3.new(1, 1, 1)
    cc.Enabled = false

    local initialShake = camShake:StartShake(3.6, 55, 5)

    -- Start with hidden face & static telegraph
    corePart.Attachment.face.Enabled = false
    corePart.Attachment.BlackTrail.Enabled = false
    corePart.Attachment.Heylois.Enabled = false
    corePart.Attachment.smoke.Enabled = true
    corePart.Attachment.BlackTrai3l.Enabled = true
    corePart.Attachment.BlackTrai2l.Enabled = true
    corePart.Part.ParticleEmitter.Enabled = false

    corePart["Static Effect"]:Play()
    task.wait(5)

    -- Pitch down static & fade out initial shake
    TweenService:Create(corePart["Static Effect"], TweenInfo.new(2), { Pitch = 0 }):Play()
    initialShake:StartFadeOut(2.5)
    task.wait(2)

    -- 3. Activate Full Freeze Phase (Blue Tint + Face + Ambience)
    local freezeShake = camShake:StartShake(1.5, 25, 2)
    cc.Enabled = true
    TweenService:Create(cc, TweenInfo.new(3), {
        TintColor = Color3.new(0.00784314, 0.188235, 1)
    }):Play()

    corePart.Attachment.face.Enabled = true
    corePart.Attachment.BlackTrail.Enabled = true
    corePart.Attachment.Heylois.Enabled = true
    corePart.Part.ParticleEmitter.Enabled = true
    corePart.Ambience:Play()
    corePart.AmbienceFar:Play()

    local isDespawning = false

    -- 4. Cold Damage Loop (5 HP/sec unless holding a lit Lighter)
    task.spawn(function()
        while entity.Parent and not isDespawning do
            task.wait(1)
            if isDespawning then break end

            local currentChar = LocalPlayer.Character
            local hum = currentChar and currentChar:FindFirstChildOfClass("Humanoid")

            if hum and hum.Health > 0 then
                if not HasLitLighter(currentChar) then
                    hum:TakeDamage(5)
                end

                if hum.Health <= 0 then
                    ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = "FrostBite"
                    firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
                        "You died to who you call Frostbite...",
                        "He will spawn in the middle and start freezing the room.",
                        "Find something that has heat to keep you warm!"
                    }, "Blue")
                end
            end
        end
    end)

    -- 5. Wait Until Player Opens the Next Door to Despawn
    ReplicatedStorage.GameData.LatestRoom:GetPropertyChangedSignal("Value"):Wait()
    isDespawning = true

    freezeShake:StartFadeOut(15)
    initialShake:StartFadeOut(1)
    corePart["Static Effect"]:Stop()
    corePart.Ambience:Stop()
    corePart.AmbienceFar:Stop()

    -- 6. Distorted Scream & Particle Fadeout
    local scream = Instance.new("Sound", corePart)
    scream.Name = "ahhhhhh"
    scream.MaxDistance = 500
    scream.Pitch = 0.24
    scream.PlaybackSpeed = 0.24
    scream.RollOffMode = Enum.RollOffMode.InverseTapered
    scream.SoundId = "rbxassetid://6305809364"

    local flange1 = Instance.new("FlangeSoundEffect", scream)
    flange1.Rate = 0.75
    flange1.Depth = 1
    flange1.Mix = 0.73

    local distort = Instance.new("DistortionSoundEffect", scream)
    distort.Level = 0.98

    local flange2 = Instance.new("FlangeSoundEffect", scream)
    flange2.Rate = 0.25
    flange2.Depth = 1
    flange2.Mix = 1

    scream:Play()

    corePart.Attachment.face.Enabled = false
    corePart.Attachment.BlackTrail.Enabled = false
    corePart.Attachment.Heylois.Enabled = false
    corePart.Part.ParticleEmitter.Enabled = false

    scream.Ended:Wait()

    corePart.Attachment.BlackTrai3l.Enabled = false
    corePart.Attachment.BlackTrai2l.Enabled = false
    corePart.Attachment.smoke.Enabled = false

    task.wait(2)
    entity:Destroy()

    -- Restore normal room lighting tint
    local restoreTween = TweenService:Create(cc, TweenInfo.new(2), {
        TintColor = Color3.new(1, 1, 1)
    })
    restoreTween:Play()
    restoreTween.Completed:Wait()
    cc:Destroy()
end
