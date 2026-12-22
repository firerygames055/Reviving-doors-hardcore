--- main frostbite script
local players = game:GetService("Players")
local lighting = game:GetService("Lighting")
local replicatedStorage = game:GetService("ReplicatedStorage")
local tweenService = game:GetService("TweenService")
local debris = game:GetService("Debris")
local workspaceService = game:GetService("Workspace")

local localPlayer = players.LocalPlayer

-- 1. Ensure current & future rooms have "Nodes" folders so FrostBite can find the room center
local function setupRoomNodes(room)
	if not room then return end
	for _, descendant in pairs(room:GetDescendants()) do
		if descendant:IsA("Folder") and descendant.Name == "PathfindNodes" then
			if descendant.Parent and not descendant.Parent:FindFirstChild("Nodes") then
				local nodesClone = descendant:Clone()
				nodesClone.Name = "Nodes"
				nodesClone.Parent = descendant.Parent
			end
		end
	end
end

for _, room in pairs(workspaceService.CurrentRooms:GetChildren()) do
	setupRoomNodes(room)
end

workspaceService.CurrentRooms.ChildAdded:Connect(function(room)
	task.wait(0.2)
	setupRoomNodes(room)
end)

-- 2. Death Message Helper
local function triggerDeathMessage(messages, cause)
	task.spawn(function()
		for _ = 1, 50 do
			task.wait()
			pcall(function()
				local stats = replicatedStorage:FindFirstChild("GameStats")
				local playerStats = stats and stats:FindFirstChild("Player_" .. localPlayer.Name)
				if playerStats and playerStats:FindFirstChild("Total") then
					playerStats.Total.DeathCause.Value = cause
				end
				if replicatedStorage:FindFirstChild("RemotesFolder") and replicatedStorage.RemotesFolder:FindFirstChild("DeathHint") and firesignal then
					firesignal(replicatedStorage.RemotesFolder.DeathHint.OnClientEvent, messages, "Blue")
				end
			end)
		end
	end)
end

-- 3. Heat Source Helper (Checks for lit Lighter, Candle, or nearby lit Fireplace)
local function hasHeatSource(character)
	if not character then return false end

	-- Check equipped tools (Lighter or Candle)
	for _, toolName in ipairs({"Lighter", "Candle"}) do
		local tool = character:FindFirstChild(toolName)
		if tool then
			if tool:GetAttribute("Enabled") == true or tool:GetAttribute("Lit") == true or tool:GetAttribute("On") == true then
				return true
			end
			for _, descendant in ipairs(tool:GetDescendants()) do
				if (descendant:IsA("Light") or descendant:IsA("ParticleEmitter")) and descendant.Enabled == true then
					return true
				end
			end
		end
	end

	-- Check if standing within 12 studs of a lit fireplace/fire in the current room
	local root = character:FindFirstChild("HumanoidRootPart")
	if root then
		local latestRoom = workspaceService.CurrentRooms:FindFirstChild(tostring(replicatedStorage.GameData.LatestRoom.Value))
		if latestRoom then
			for _, obj in ipairs(latestRoom:GetDescendants()) do
				-- Legacy Roblox Fire object
				if obj:IsA("Fire") and obj.Enabled and obj.Parent and obj.Parent:IsA("BasePart") then
					if (obj.Parent.Position - root.Position).Magnitude <= 12 then
						return true
					end
				end

				-- Modern DOORS Fireplace models using PointLight / ParticleEmitter
				if (obj:IsA("Model") or obj:IsA("BasePart")) and string.lower(obj.Name):find("fireplace") then
					local firePos = obj:IsA("BasePart") and obj.Position or obj:GetPivot().Position
					if (firePos - root.Position).Magnitude <= 12 then
						for _, sub in ipairs(obj:GetDescendants()) do
							if (sub:IsA("Light") or sub:IsA("ParticleEmitter") or sub:IsA("Fire")) and sub.Enabled == true then
								return true
							end
						end
					end
				end
			end
		end
	end

	return false
end

-- 4. Main FrostBite Spawner Function
local function spawnFrostBite()
	if workspaceService:FindFirstChild("SeekMovingNewClone") or workspaceService.CurrentRooms:FindFirstChild("50") then
		warn("[FrostBite] Cannot spawn during Seek chase or Door 50 Figure room.")
		return
	end

	local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
	local currentCamera = workspaceService.CurrentCamera

	local cameraShaker = require(replicatedStorage:WaitForChild("CameraShaker"))
	local shaker = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCFrame)
		currentCamera.CFrame = currentCamera.CFrame * shakeCFrame
	end)
	shaker:Start()

	-- Load FrostBite Model
	local objects = game:GetObjects("rbxassetid://12272255258")
	local frostBiteContainer = objects and objects[1]
	if not frostBiteContainer then
		warn("[FrostBite] Failed to load FrostBite model asset (12272255258).")
		return
	end
	frostBiteContainer.Parent = workspaceService

	local frostyNew = frostBiteContainer:WaitForChild("FrostyNew")
	frostyNew.Anchored = true
	frostyNew.CanCollide = false
	local attachment = frostyNew:WaitForChild("Attachment")

	-- Position FrostBite in the dead center of the current room
	local currentRoom = workspaceService.CurrentRooms:FindFirstChild(tostring(replicatedStorage.GameData.LatestRoom.Value))
	if currentRoom then
		setupRoomNodes(currentRoom)
		local targetCFrame = nil

		local entrance = currentRoom:FindFirstChild("RoomEntrance")
		local exit = currentRoom:FindFirstChild("RoomExit")
		local nodes = currentRoom:FindFirstChild("Nodes")

		if nodes and #nodes:GetChildren() >= 3 then
			local nodeList = nodes:GetChildren()
			table.sort(nodeList, function(a, b)
				return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
			end)
			local midNode = nodeList[math.ceil(#nodeList / 2)]
			targetCFrame = midNode.CFrame
		elseif entrance and exit then
			local midPos = (entrance.Position + exit.Position) / 2
			targetCFrame = CFrame.new(midPos)
		else
			local boxCFrame, _ = currentRoom:GetBoundingBox()
			targetCFrame = boxCFrame
		end

		frostyNew.CFrame = targetCFrame + Vector3.new(0, 11, 0)
	end

	-- Create blue freezing ColorCorrection effect
	local freezeTint = Instance.new("ColorCorrectionEffect")
	freezeTint.Name = "FrostBiteTint"
	freezeTint.Parent = lighting
	freezeTint.TintColor = Color3.new(1, 1, 1)
	freezeTint.Enabled = false

	-- Phase 1: Buildup & Static Warning (7 seconds total before freezing begins)
	local buildupShake = shaker:StartShake(3.6, 55, 5)

	attachment.face.Enabled = false
	attachment.BlackTrail.Enabled = false
	attachment.Heylois.Enabled = false
	attachment.smoke.Enabled = true
	attachment.BlackTrai3l.Enabled = true
	attachment.BlackTrai2l.Enabled = true
	frostyNew.Part.ParticleEmitter.Enabled = false

	frostyNew["Static Effect"]:Play()
	task.wait(5)

	frostyNew["Static Effect"]:Play()
	tweenService:Create(frostyNew["Static Effect"], TweenInfo.new(2), { Pitch = 0 }):Play()
	buildupShake:StartFadeOut(2.5)
	task.wait(2)

	-- Start FrostBite's attack audio right when freezing begins
	local frostythesnowman = Instance.new("Sound")
	frostythesnowman.Parent = workspaceService
	frostythesnowman.Name = "Frostbite_Attack"
	frostythesnowman.SoundId = "rbxassetid://127072724991408"
	frostythesnowman.Volume = 3
	frostythesnowman.PlaybackSpeed = 1
	frostythesnowman.Looped = true
	frostythesnowman:Play()

	-- Phase 2: Active Freezing (start dealing damage)
	local activeShake = shaker:StartShake(2, 55, 25, nil, Vector3.new(5, 5, 5))
	freezeTint.Enabled = true
	tweenService:Create(freezeTint, TweenInfo.new(7), {
		TintColor = Color3.new(0.00784314, 0.188235, 1),
	}):Play()

	local isFreezing = true
	task.spawn(function()
		while isFreezing and frostBiteContainer.Parent do
			task.wait(1)
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			if hum and hum.Health > 0 then
				if not hasHeatSource(char) then
					hum:TakeDamage(5)
					if hum.Health < 10 then
						isFreezing = false
						local success = pcall(function()
							if replicatesignal and localPlayer.Kill then
								replicatesignal(localPlayer.Kill)
							else
								hum.Health = 0
							end
						end)
						if not success then
							hum.Health = 0
						end
						triggerDeathMessage({
							"You died to who you call FrostBite...",
							"He will spawn in the middle and start freezing the room.",
							"Find something that has heat to keep you warm!",
						}, "FrostBite")
						break
					end
				end
			end
		end
	end)

	attachment.face.Enabled = true
	attachment.BlackTrail.Enabled = true
	attachment.Heylois.Enabled = true
	attachment.smoke.Enabled = true
	attachment.BlackTrai3l.Enabled = true
	attachment.BlackTrai2l.Enabled = true
	frostyNew.Part.ParticleEmitter.Enabled = true

	frostyNew.Ambience:Play()
	frostyNew.AmbienceFar:Play()

	-- Phase 3: Wait until the player opens the next door to despawn FrostBite
	replicatedStorage.GameData.LatestRoom:GetPropertyChangedSignal("Value"):Wait()
	isFreezing = false

	-- Immediately stop attack audio when room changes
	frostythesnowman:Stop()
	frostythesnowman:Destroy()

	activeShake:StartFadeOut(15)
	buildupShake:StartFadeOut(1)

	frostyNew["Static Effect"]:Stop()
	frostyNew.Ambience:Stop()
	frostyNew.AmbienceFar:Stop()

	-- Distorted despawn scream
	local despawnScream = Instance.new("Sound", frostyNew)
	despawnScream.Name = "ahhhhhh"
	despawnScream.MaxDistance = 500
	despawnScream.Pitch = 0.24
	despawnScream.PlaybackSpeed = 0.24
	despawnScream.RollOffMode = Enum.RollOffMode.InverseTapered
	despawnScream.SoundId = "rbxassetid://6305809364"

	local flange1 = Instance.new("FlangeSoundEffect", despawnScream)
	flange1.Rate = 0.75
	flange1.Depth = 1
	flange1.Mix = 0.73

	local distortion = Instance.new("DistortionSoundEffect", despawnScream)
	distortion.Level = 0.98

	local flange2 = Instance.new("FlangeSoundEffect", despawnScream)
	flange2.Rate = 0.25
	flange2.Depth = 1
	flange2.Mix = 1

	despawnScream:Play()

	attachment.face.Enabled = false
	attachment.BlackTrail.Enabled = false
	attachment.Heylois.Enabled = false
	attachment.smoke.Enabled = true
	attachment.BlackTrai3l.Enabled = true
	attachment.BlackTrai2l.Enabled = true
	frostyNew.Part.ParticleEmitter.Enabled = false

	despawnScream.Ended:Wait()

	attachment.BlackTrai3l.Enabled = false
	attachment.BlackTrai2l.Enabled = false
    attachment.smoke.Enabled = false
task.wait(2)
frostBiteContainer:Destroy()
local clearTint = tweenService:Create(freezeTint, TweenInfo.new(7), {
TintColor = Color3.new(1, 1, 1),
})
clearTint:Play()
debris:AddItem(freezeTint, 8)
end

-- Execute FrostBite
spawnFrostBite()
