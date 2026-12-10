local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local inDarkDepths = false

-- 1. Global Fog, Bulb Flicker Sound & Guiding Light Music Tweaks
Lighting.FogColor = Color3.fromRGB(0, 0, 0)
Lighting.FogStart = 5
Lighting.FogEnd = 800

-- Replaces the default light flicker/zap sound
ReplicatedStorage.Sounds.BulbZap.SoundId = "rbxassetid://4398878054"

-- Lowers Guiding Light death music pitch for Hardcore atmosphere
local blueMusic = LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.Health.Music.Blue
blueMusic.SoundId = "rbxassetid://10472612727"
blueMusic.Pitch = 0.55

-- 2. Room Light Fixture & Chandelier Overhaul (Doors untouched)
local function ChangeRoomStyle(room, mode, customLightStandTemplate)
    if not room or not room:FindFirstChild("Assets") then return end

    -- Remove chandeliers once entering The Dark Depths (Door 53+)
    if mode == "Chandelier" then
        for _, obj in pairs(room.Assets:GetDescendants()) do
            if obj.Name == "Chandelier" then
                obj:Destroy()
            end
        end
    end

    -- Replace or destroy LightStands depending on room progression
    local fixturesFolder = room.Assets:FindFirstChild("Light_Fixtures")
    if fixturesFolder then
        for _, obj in pairs(fixturesFolder:GetDescendants()) do
            if obj.Name == "LightStand" then
                if ReplicatedStorage.GameData.LatestRoom.Value < 51 and customLightStandTemplate then
                    local newStand = customLightStandTemplate:Clone()
                    newStand.Parent = fixturesFolder
                    newStand:PivotTo(obj:GetPivot())

                    -- Sync custom neon & dust particles when lights flicker/turn off
                    local pointLight = newStand.LightFixture.PointLight
                    pointLight.Changed:Connect(function()
                        local enabled = pointLight.Enabled
                        newStand.LightFixture.Neon.atachm["Ok you cannot tell me this isnt good"].Enabled = enabled
                        newStand.LightFixture.Neon["Bright sh idfk"].ParticleEmitter.Enabled = enabled
                        newStand.LightFixture:WaitForChild("Dust").ParticleEmitter.Enabled = enabled
                    end)
                    obj:Destroy()
                else
                    -- After Door 50, destroy LightStands completely for total darkness
                    obj:Destroy()
                end
            end
        end
    end
end

-- 3. Dark Room Trigger (Destroys lights & pushes fog when Ambience_Dark plays)
workspace.Ambience_Dark.Played:Connect(function()
    inDarkDepths = true
    task.wait(0.01)
    local latestRoom = workspace.CurrentRooms:FindFirstChild(tostring(ReplicatedStorage.GameData.LatestRoom.Value))
    if latestRoom and latestRoom:FindFirstChild("Assets") and latestRoom.Assets:FindFirstChild("Light_Fixtures") then
        latestRoom.Assets.Light_Fixtures:Destroy()
    end
    workspace.Ambience_Dark:Stop()
    Lighting.FogStart = 10
    Lighting.FogEnd = 10000000
end)

-- 4. Room Progression Hook (Triggers Dark Depths & Room Style updates)
ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function(roomNum)
    if roomNum == 53 then
        inDarkDepths = true
    end

    local currentRoom = workspace.CurrentRooms:FindFirstChild(tostring(roomNum))
    if currentRoom then
        if roomNum >= 52 and inDarkDepths then
            ChangeRoomStyle(currentRoom, "Chandelier")
        else
            ChangeRoomStyle(currentRoom)
        end
    end
end)
