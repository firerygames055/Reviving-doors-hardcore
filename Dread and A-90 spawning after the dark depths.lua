local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LatestRoom = ReplicatedStorage:WaitForChild("GameData"):WaitForChild("LatestRoom")

-- Helper to avoid spawning during boss encounters
local function isBossActive()
    return workspace:FindFirstChild("SeekMovingNewClone")
        or workspace:FindFirstChild("FigureRig")
        or workspace:FindFirstChild("GrumbleRig")
        or workspace:FindFirstChild("TrueSeek")
        or workspace.CurrentRooms:FindFirstChild("50")
        or workspace.CurrentRooms:FindFirstChild("100")
end

-- Wait until the player reaches The Dark Depths (Door 53+)
while LatestRoom.Value < 53 do
    LatestRoom.Changed:Wait()
end

-- 1. Cower (A-90) Attack Loop (Every 90 - 125 seconds after Door 53)
task.spawn(function()
    while true do
        task.wait(math.random(90, 125))
        if not isBossActive() then
            task.spawn(function()
                loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/A-90.lua"))()
            end)
        end
    end
end)

-- 2. Dread Attack Loop (Every 185 seconds after Door 53)
task.spawn(function()
    while true do
        task.wait(185)
        -- Prevent stacking multiple Dreads if one is still active in the room
        if not isBossActive() and not workspace:FindFirstChild("Dread") then
            task.spawn(function()
                loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Dread.lua"))()
            end)
        end
    end
end)
