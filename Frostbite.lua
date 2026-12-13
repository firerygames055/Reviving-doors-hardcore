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

-- 2. Helper Functions (Custom GitHub Audio & Death Message)
local function makeCustomSound(url, fileName)
	local fullName = tostring(fileName) .. ".mp3"
	if not isfile(fullName) then
		local ok, data = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and data then
			writefile(fullName, data)
		else
			warn("[FrostBite] Failed to download custom sound: " .. url)
			return nil
		end
	end

	local assetFunc = getcustomasset or getsynasset
	if not assetFunc then return nil end

	local sound = Instance.new("Sound")
	sound.SoundId = assetFunc(fullName)
	return sound
end

local function triggerDeathMessage(messages, cause)
	task.spawn(function()
		for _ = 1, 50 do
			task.wait()
			local stats = replicatedStorage:FindFirstChild("GameStats")
			local playerStats = stats and stats:FindFirstChild("Player_" .. localPlayer.Name)
			if playerStats and playerStats:FindFirstChild("Total") then
				playerStats.Total.DeathCause.Value = cause
			end
			firesignal(replicatedStorage.RemotesFolder.DeathHint.OnClientEvent, messages, "Blue")
		end
	end)
end

-- Preload your custom FrostBite freeze sound
local baseFreezeSound = makeCustomSound(
	"https://github.com/Kotyara19k-Doorsspawner/Random-files/raw/refs/heads/main/FrostBiteHasSpawnedAndFrozenTheRoom.mp3",
	"FrostBiteFrozen"
)

-- 3. Main FrostBite Spawner Function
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

	-- Position FrostBite in the center of the current room
	local currentRoom = workspaceService.CurrentRooms:FindFirstChild(tostring(replicatedStorage.GameData.LatestRoom.Value))
	if currentRoom then
		setupRoomNodes(currentRoom)
		local nodes = currentRoom:FindFirstChild("Nodes")
		local centerPart = currentRoom:FindFirstChild("Base") or currentRoom:FindFirstChild("RoomEntrance")
		if nodes and #nodes:GetChildren() > 0 then
			local midIdx = math.floor(#nodes:GetChildren() / 2)
			if midIdx > 0 and nodes:FindFirstChild(tostring(midIdx)) then
				centerPart = nodes[tostring(midIdx)]
			end
		end
		if centerPart then
			frostyNew.CFrame = centerPart.CFrame + Vector3.new(0, 11, 0)
		end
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

	-- Phase 2: Active Freezing (Play custom freeze audio & start dealing damage)
	local activeFreezeSound
	if baseFreezeSound then
		activeFreezeSound = baseFreezeSound:Clone()
		activeFreezeSound.Name = "FrostBiteFreezeAudio"
		activeFreezeSound.Volume = 3
		activeFreezeSound.Parent = workspaceService
		activeFreezeSound:Play()
	end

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
				-- Check if the player has an active, lit Lighter equipped
				local isWarm = false
				local lighter = char:FindFirstChild("Lighter")
				if lighter then
					local effectsHolder = lighter:FindFirstChild("EffectsHolder")
					local attachOn = effectsHolder and effectsHolder:FindFirstChild("AttachOn")
					local flame = attachOn and attachOn:FindFirstChildWhichIsA("ParticleEmitter")
					if flame and flame.Enabled == true then
						isWarm = true
					end
				end

				if not isWarm then
					hum:TakeDamage(5)
					if hum.Health < 10 then
						isFreezing = false
						replicatesignal(localPlayer.Kill)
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

	activeShake:StartFadeOut(15)
	buildupShake:StartFadeOut(1)

	frostyNew["Static Effect"]:Stop()
	frostyNew.Ambience:Stop()
	frostyNew.AmbienceFar:Stop()

	if activeFreezeSound then
		activeFreezeSound:Stop()
		activeFreezeSound:destroy()
	end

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

-- Execute FrostBite immediately when script is run
spawnFrostBite()
