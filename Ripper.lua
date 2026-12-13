local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local tweenService = game:GetService("TweenService")
local debris = game:GetService("Debris")
local workspaceService = game:GetService("Workspace")
local runService = game:GetService("RunService")
local badgeService = game:GetService("BadgeService")

local localPlayer = players.LocalPlayer
local mainUI = localPlayer:WaitForChild("PlayerGui"):FindFirstChild("MainUI")

-- 1. Ensure current & future rooms have "Nodes" folders for Ripper's pathfinding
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

-- 2. Helper functions (Custom Audio, Death Hint, Badge Popup)
local function makeCustomSound(url, fileName)
	local fullName = tostring(fileName) .. ".mp3"
	if not isfile(fullName) then
		writefile(fullName, game:HttpGet(url))
	end
	local sound = Instance.new("Sound")
	sound.SoundId = (getcustomasset or getsynasset)(fullName)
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

local function createBadge(title, desc, reason, badgeId, fallbackIconId)
	if not mainUI or not mainUI.Parent or not mainUI.Parent:FindFirstChild("GlobalUI") then return end

	local iconId = tostring(fallbackIconId or "11816152645")
	if badgeId then
		local ok, info = pcall(function()
			return badgeService:GetBadgeInfoAsync(badgeId)
		end)
		if ok and info and info.IconImageId then
			iconId = tostring(info.IconImageId)
		end
	end

	local liveAchievement = mainUI.Parent.GlobalUI.AchievementsHolder.Achievement:Clone()
	liveAchievement.Size = UDim2.new(0, 0, 0, 0)
	liveAchievement.Frame.Position = UDim2.new(1.1, 0, 0, 0)
	liveAchievement.Name = "LiveAchievement"
	liveAchievement.Visible = true
	liveAchievement.Parent = mainUI.Parent.GlobalUI.AchievementsHolder
	liveAchievement.Frame.Details.Title.Text = title
	liveAchievement.Frame.Details.Desc.Text = desc
	liveAchievement.Frame.Details.Reason.Text = reason
	liveAchievement.Frame.ImageLabel.Image = "rbxassetid://" .. iconId
	liveAchievement.Sound:Play()
	liveAchievement:TweenSize(UDim2.new(1, 0, 0.2, 0), Enum.EasingDirection.In, Enum.EasingStyle.Quad, 0.8, true)

	task.wait(0.8)
	liveAchievement.Frame:TweenPosition(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.5, true)
	tweenService:Create(
		liveAchievement.Frame.Glow,
		TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ ImageTransparency = 1 }
	):Play()
	task.wait(8)
	liveAchievement.Frame:TweenPosition(UDim2.new(1.1, 0, 0, 0), Enum.EasingDirection.In, Enum.EasingStyle.Quad, 0.5, true)
	task.wait(0.5)
	liveAchievement:TweenSize(UDim2.new(1, 0, -0.1, 0), Enum.EasingDirection.InOut, Enum.EasingStyle.Quad, 0.5, true)
	task.wait(0.5)
	liveAchievement:Destroy()
end

-- 3. Ripper Jumpscare Sequence
local function playRipperJumpscare(ripperModel)
	local noiseGui = Instance.new("ScreenGui")
	noiseGui.Name = "Noise"
	noiseGui.IgnoreGuiInset = true
	noiseGui.Parent = localPlayer:WaitForChild("PlayerGui")

	local staticImg = Instance.new("ImageLabel")
	staticImg.Parent = noiseGui
	staticImg.BackgroundTransparency = 1
	staticImg.Size = UDim2.new(1, 0, 1, 0)
	staticImg.Image = "rbxassetid://236542974"
	staticImg.ImageTransparency = 1

	task.spawn(function()
		local character = localPlayer.Character
		if not character then return end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		local jumpscareClone = ripperModel:Clone()
		jumpscareClone.Parent = workspaceService
		jumpscareClone.CFrame = ripperModel.CFrame

		for _, desc in pairs(jumpscareClone:GetDescendants()) do
			if desc:IsA("ParticleEmitter") then
				desc.Texture = "rbxassetid://11816152645"
				desc:Clear()
				desc:Emit(10)
				task.spawn(function()
					desc.Rate = 9999
					task.wait(0.25)
					desc.TimeScale = 0
				end)
			elseif desc:IsA("Decal") or desc:IsA("Texture") then
				desc.Texture = "rbxassetid://11816152645"
			elseif desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
				desc.Image = "rbxassetid://11816152645"
			elseif desc:IsA("Sound") then
				desc.Volume = 0
			end
		end

		ripperModel:Destroy()

		local earRinging = Instance.new("Sound", workspaceService)
		earRinging.SoundId = "rbxassetid://372770465"
		earRinging.Volume = 0
		earRinging.Pitch = 0.7

		local okSound, screamSound = pcall(function()
			return makeCustomSound(
				"https://github.com",
				"ripperscare"
			)
		end)

		if not okSound or not screamSound then
			screamSound = Instance.new("Sound")
			screamSound.SoundId = "rbxassetid://10483790459"
		end
		screamSound.Parent = workspaceService
		screamSound.Volume = 3
		screamSound.Pitch = 1

		local camAnchor = Instance.new("Part", workspaceService)
		camAnchor.Transparency = 1
		camAnchor.CanCollide = false
		camAnchor.CanTouch = false
		camAnchor.Anchored = true
		camAnchor.Name = "RipperCamAnchor"

		hrp.Anchored = true
		local camera = workspaceService.CurrentCamera
		camAnchor.CFrame = camera.CFrame
		screamSound:Play()
		camera.CameraType = Enum.CameraType.Scriptable

		local glitchActive = true
		local staticTextures = { 8482795900, 236542974, 184251462, 236777652 }

		task.spawn(function()
			while glitchActive and noiseGui.Parent do
				runService.RenderStepped:Wait()
				camera.CFrame = camAnchor.CFrame
				staticImg.Image = "rbxassetid://" .. tostring(staticTextures[math.random(1, #staticTextures)])
			end
		end)

		local lookTween = tweenService:Create(
			camAnchor,
			TweenInfo.new(0.3, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
			{ CFrame = CFrame.lookAt(camAnchor.Position, jumpscareClone.Position) }
		)
		lookTween:Play()
		lookTween.Completed:Wait()

		task.wait(1)
		tweenService:Create(staticImg, TweenInfo.new(2), { ImageTransparency = 0 }):Play()
		earRinging:Play()
		tweenService:Create(earRinging, TweenInfo.new(2), { Volume = 10 }):Play()

		task.wait(2)
		glitchActive = false

		tweenService:Create(staticImg, TweenInfo.new(1), { ImageTransparency = 1 }):Play()
		tweenService:Create(earRinging, TweenInfo.new(1), { Volume = 0 }):Play()

		jumpscareClone.Anchored = false
		jumpscareClone.CanCollide = false
		hrp.Anchored = false
		camera.CameraType = Enum.CameraType.Custom

		replicatesignal(localPlayer.Kill)
		triggerDeathMessage({
			"You died to who you call Ripper...",
			"You can tell his presence by the lights and his scream.",
			"Hide when he does this!",
		}, "Ripper")

		debris:AddItem(jumpscareClone, 3)
		debris:AddItem(camAnchor, 3)
		debris:AddItem(earRinging, 3)
		debris:AddItem(noiseGui, 2)
	end)
end

-- 4. Main Ripper Spawner Function
local badgeAwarded = false

local function spawnRipper()
	if workspaceService:FindFirstChild("SeekMovingNewClone") or workspaceService.CurrentRooms:FindFirstChild("50") then
		warn("[Ripper] Cannot spawn during Seek chase or Door 50 Figure room.")
		return
	end

	local cameraShaker = require(replicatedStorage.CameraShaker)
	local currentCamera = workspaceService.CurrentCamera
	local shaker = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCFrame)
		currentCamera.CFrame = currentCamera.CFrame * shakeCFrame
	end)
	shaker:Start()
	shaker:Shake(cameraShaker.Presets.Earthquake)

	-- Turn room lights red
	task.spawn(function()
		task.wait(1.5)
		local redTweenInfo = TweenInfo.new(3)
		local redColor = { Color = Color3.new(1, 0, 0.133333) }
		for _, obj in pairs(workspaceService.CurrentRooms:GetDescendants()) do
			if obj:IsA("Light") then
				tweenService:Create(obj, redTweenInfo, redColor):Play()
				if obj.Parent and obj.Parent.Name == "LightFixture" then
					tweenService:Create(obj.Parent, redTweenInfo, redColor):Play()
				end
			end
		end
	end)

	-- Load Ripper Model
	local objects = game:GetObjects("rbxassetid://12797541507")
	local ripperContainer = objects and objects[1]
	if not ripperContainer then
		warn("[Ripper] Failed to load Ripper model asset (12797541507).")
		return
	end
	ripperContainer.Parent = workspaceService

	local ripe = ripperContainer:WaitForChild("Ripe")
	ripe.Anchored = true
	ripe.CanCollide = false
	ripe.Ambush.Volume = 0

	-- Ensure all visual effects/particles on Ripper are enabled
	for _, desc in pairs(ripperContainer:GetDescendants()) do
		if desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Trail") or desc:IsA("PointLight") then
			desc.Enabled = true
		end
	end

	-- Find the first currently loaded room so Ripper has a valid starting position
	local latestRoomVal = replicatedStorage.GameData.LatestRoom.Value
	local startRoomNum = latestRoomVal
	for r = 1, latestRoomVal do
		if workspaceService.CurrentRooms:FindFirstChild(tostring(r)) then
			startRoomNum = r
			break
		end
	end

	local heightOffset = Vector3.new(0, 5, 0)
	local firstRoom = workspaceService.CurrentRooms:FindFirstChild(tostring(startRoomNum))
	if firstRoom then
		if firstRoom:FindFirstChild("RoomEntrance") then
			ripe.CFrame = firstRoom.RoomEntrance.CFrame + heightOffset
elseif firstRoom:FindFirstChild("Nodes") and firstRoom.Nodes:FindFirstChild("1") then
ripe.CFrame = firstRoom.Nodes["1"].CFrame + heightOffset
end
end
local spawnSound = ripe.Spawn:Clone()
spawnSound.Parent = workspaceService
spawnSound.TimePosition = 0
spawnSound.Volume = 6
spawnSound:Play()
debris:AddItem(spawnSound, 10)
local killedPlayer = false
local raycastStarted = false
local function canSeePlayer(character, maxDist)
if raycastStarted or not character or not character:FindFirstChild("HumanoidRootPart") then
return false
end
local origin = ripe.Position
local direction = (character.HumanoidRootPart.Position - origin).Unit * maxDist
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { ripperContainer }
local result = workspaceService:Raycast(origin, direction, params)
if result and result.Instance and result.Instance:IsDescendantOf(character) then
raycastStarted = true
return true
end
return false
end
-- Line-of-Sight & Proximity Shake Loop
task.spawn(function()
while ripe and ripe.Parent and not killedPlayer do
task.wait(0.2)
local char = localPlayer.Character
if char and not char:GetAttribute("Hiding") then
if canSeePlayer(char, 50) then
killedPlayer = true
playRipperJumpscare(ripe)
break
end
end
if char and char:FindFirstChild("HumanoidRootPart") then
if (ripe.Position - char.HumanoidRootPart.Position).Magnitude < 80 then
shaker:ShakeOnce(15, 25, 0, 2, 1, 6)
end
end
end
end)
-- Configure & Play Moving Ambience
ripe.Ambush:Stop()
ripe.Ambush.SoundId = "rbxassetid://6963538865"
ripe.Ambush.RollOffMinDistance = 5
ripe.Ambush.PlaybackSpeed = 0.37
ripe.Ambush.TimePosition = 0
ripe.Ambush.Volume = 10
task.wait(8)
if killedPlayer then return end
ripe.Ambush:Play()
tweenService:Create(ripe.Ambush, TweenInfo.new(6), { Volume = 0.8 }):Play()
-- Move Ripper through all loaded rooms up to LatestRoom
local speed = 100
latestRoomVal = replicatedStorage.GameData.LatestRoom.Value
for roomNum = startRoomNum, latestRoomVal do
if killedPlayer then break end
local room = workspaceService.CurrentRooms:FindFirstChild(tostring(roomNum))
if room then
setupRoomNodes(room)
local nodes = room:FindFirstChild("Nodes")
if nodes and #nodes:GetChildren() > 0 then
for nodeIdx = 1, #nodes:GetChildren() do
if killedPlayer then break end
local targetNode = nodes:FindFirstChild(tostring(nodeIdx))
if targetNode then
local dist = (ripe.Position - targetNode.Position).Magnitude
local duration = math.max(dist / speed, 0.05)
local moveTween = tweenService:Create(
ripe,
TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
{ CFrame = targetNode.CFrame + heightOffset }
)
moveTween:Play()
moveTween.Completed:Wait()
end
end
elseif room:FindFirstChild("RoomExit") then
local dist = (ripe.Position - room.RoomExit.Position).Magnitude
local duration = math.max(dist / speed, 0.05)
local moveTween = tweenService:Create(
ripe,
TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
{ CFrame = room.RoomExit.CFrame + heightOffset }
)
moveTween:Play()
moveTween.Completed:Wait()
end
end
end
if killedPlayer then return end
-- Open Latest Room Door & Despawn
local finalRoom = workspaceService.CurrentRooms:FindFirstChild(tostring(replicatedStorage.GameData.LatestRoom.Value))
if finalRoom and finalRoom:FindFirstChild("Door") and finalRoom.Door:FindFirstChild("ClientOpen") then
finalRoom.Door.ClientOpen:FireServer()
end
local despawnSound = Instance.new("Sound", ripe)
despawnSound.Volume = 10
despawnSound.SoundId = "rbxassetid://1837829565"
despawnSound:Play()
task.wait(1)
ripe.Anchored = false
ripe.CanCollide = false
debris:AddItem(ripperContainer, 5)
if not badgeAwarded then
badgeAwarded = true
createBadge("Torn Apart", "Dont leave too early..", "Encounter Ripper.", nil, "76538257597439")
end
end
-- Execute Ripper immediately when script is run
spawnRipper()
