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

task.spawn(function()
        local lighting = game:GetService("Lighting")
local replicatedStorage = game:GetService("ReplicatedStorage")
local workspaceService = game:GetService("Workspace")

local latestRoomValue = replicatedStorage:WaitForChild("GameData"):WaitForChild("LatestRoom")
local darkDepthsActive = false

local function applyDarkDepthsLighting()
	lighting.FogColor = Color3.fromRGB(0, 0, 0)
	lighting.FogStart = 10
	lighting.FogEnd = 10000000
end

local function stripRoomLights(room)
	if not room then return end
	local assets = room:FindFirstChild("Assets")
	if not assets then return end

	for _, desc in pairs(assets:GetDescendants()) do
		if desc.Name == "Chandelier" or desc.Name == "LightStand" then
			desc:Destroy()
		end
	end
end

local function activateDarkDepths(roomNum)
	if roomNum < 53 then return end
	darkDepthsActive = true

	applyDarkDepthsLighting()
	local room = workspaceService.CurrentRooms:FindFirstChild(tostring(roomNum))
	stripRoomLights(room)
end

-- Override Ambience_Dark ONLY after Door 53 has been reached
local ambienceDark = workspaceService:FindFirstChild("Ambience_Dark")
if ambienceDark then
	ambienceDark.Played:Connect(function()
		if not darkDepthsActive and latestRoomValue.Value < 53 then
			return
		end

		task.wait(0.01)
		local room = workspaceService.CurrentRooms:FindFirstChild(tostring(latestRoomValue.Value))
		local assets = room and room:FindFirstChild("Assets")
		local fixtures = assets and assets:FindFirstChild("Light_Fixtures")
		if fixtures then
			fixtures:Destroy()
		end

		ambienceDark:Stop()
		applyDarkDepthsLighting()
	end)
end

-- Check on script execution & listen for Door 53+
if latestRoomValue.Value >= 53 then
	activateDarkDepths(latestRoomValue.Value)
end

latestRoomValue.Changed:Connect(function(newRoomNum)
	if newRoomNum >= 53 then
		activateDarkDepths(newRoomNum)
	end
end)
    end)
