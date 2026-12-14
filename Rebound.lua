local players = game:GetService("Players")
local lighting = game:GetService("Lighting")
local replicatedStorage = game:GetService("ReplicatedStorage")
local tweenService = game:GetService("TweenService")
local debris = game:GetService("Debris")
local workspaceService = game:GetService("Workspace")
local badgeService = game:GetService("BadgeService")

local localPlayer = players.LocalPlayer
local mainUI = localPlayer:WaitForChild("PlayerGui"):FindFirstChild("MainUI")

-- 1. Ensure current & future rooms have "Nodes" folders for Rebound's pathfinding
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

local function createBadge(title, desc, reason, badgeId, fallbackIconId)
	if not mainUI or not mainUI.Parent or not mainUI.Parent:FindFirstChild("GlobalUI") then return end

	local iconId = tostring(fallbackIconId or "10914800940")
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

-- 3. Rebound Jumpscare Sequence
local function playReboundJumpscare()
	local reboundJs = Instance.new("ScreenGui")
	reboundJs.Name = "ReboundJs"
	reboundJs.IgnoreGuiInset = true
	reboundJs.Parent = localPlayer:WaitForChild("PlayerGui")

	local staticImg = Instance.new("ImageLabel")
	staticImg.Name = "Static"
	staticImg.Parent = reboundJs
	staticImg.BackgroundColor3 = Color3.fromRGB(0, 63, 139)
	staticImg.BackgroundTransparency = 1
	staticImg.BorderSizePixel = 0
	staticImg.Size = UDim2.new(1, 0, 1, 0)
	staticImg.Image = "rbxassetid://236543215"
	staticImg.ImageColor3 = Color3.fromRGB(0, 255, 255)
	staticImg.ImageTransparency = 1

	local reboundImg = Instance.new("ImageLabel")
	reboundImg.Name = "Rebound"
	reboundImg.Parent = reboundJs
	reboundImg.BackgroundColor3 = Color3.fromRGB(0, 63, 139)
	reboundImg.BackgroundTransparency = 1
	reboundImg.BorderSizePixel = 0
	reboundImg.Position = UDim2.new(0.486631036, 0, 0.479363143, 0)
	reboundImg.Size = UDim2.new(0.0267379656, 0, 0.0387096703, 0)
	reboundImg.Image = "rbxassetid://10914800940"

	local jsSize = Instance.new("ImageLabel")
	jsSize.Name = "JSSIZE"
	jsSize.Parent = reboundJs
	jsSize.BackgroundTransparency = 1
	jsSize.Position = UDim2.new(-0.586452842, 0, -1.25140607, 0)
	jsSize.Size = UDim2.new(2.12834215, 0, 3.08128953, 0)
	jsSize.Visible = false
	jsSize.Image = "rbxassetid://10914800940"

	-- Static flicker loop
	task.spawn(function()
		while reboundJs.Parent do
			staticImg.Image = "rbxassetid://236543215"
			task.wait(0.02)
			staticImg.Rotation = 0
			task.wait(0.02)
			staticImg.Rotation = 180
			task.wait(0.02)
			staticImg.Image = "rbxassetid://236777652"
			task.wait(0.02)
			staticImg.Rotation = 0
			task.wait(0.02)
			staticImg.Rotation = 180
			task.wait(0.02)
		end
	end)

	-- Jumpscare animation & kill
	task.spawn(function()
		local okKill, killSound = pcall(function()
			return makeCustomSound(
				"https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundMurder.mp3",
				"ReboundMurder"
			)
		end)
		if not okKill or not killSound then
			killSound = Instance.new("Sound")
			killSound.SoundId = "rbxassetid://10483837590"
		end
		killSound.Parent = workspaceService
		killSound.Volume = 2

		tweenService:Create(staticImg, TweenInfo.new(0.5), {
			BackgroundTransparency = 0,
			ImageTransparency = 0.8,
		}):Play()
		tweenService:Create(reboundImg, TweenInfo.new(0.5), {
			Size = jsSize.Size,
			Position = jsSize.Position,
		}):Play()

		killSound:Play()
		task.spawn(function()
			task.wait(0.3)
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local success = pcall(function()
				if replicatesignal and localPlayer.Kill then
					replicatesignal(localPlayer.Kill)
				elseif hum then
					hum.Health = 0
				end
			end)
			if not success and hum then
				hum.Health = 0
			end

			triggerDeathMessage({
				"You died to who you call Rebound...",
				"He makes his presence known and keeps coming back...",
				"Hide when this happens!",
			}, "Rebound")
		end)

		task.wait(0.5)
		tweenService:Create(staticImg, TweenInfo.new(1), {
			BackgroundTransparency = 1,
			ImageTransparency = 1,
		}):Play()
		tweenService:Create(reboundImg, TweenInfo.new(0.3), {
			ImageTransparency = 1,
		}):Play()

		task.wait(1)
		killSound:Destroy()
		reboundJs:Destroy()
	end)
end

-- 4. Single Rebound Pass (Spawns ahead and rushes backwards through rooms)
local function runReboundPass(shaker)
	if workspaceService:FindFirstChild("SeekMovingNewClone") or workspaceService.CurrentRooms:FindFirstChild("50") then
		return
	end

	local objects = game:GetObjects("rbxassetid://12254145022")
	local reboundContainer = objects and objects[1]
	if not reboundContainer then
		warn("[Rebound] Failed to load Rebound model asset (12254145022).")
		return
	end
	reboundContainer.Parent = workspaceService

	local rebound = reboundContainer:WaitForChild("Rebound")
	rebound.Anchored = true
	rebound.CanCollide = false

	for _, desc in pairs(reboundContainer:GetDescendants()) do
		if desc:IsA("ParticleEmitter") or desc:IsA("PointLight") then
			desc.Enabled = true
		end
	end

	local heightOffset = Vector3.new(0, 0.6, 0)
	local latestVal = replicatedStorage.GameData.LatestRoom.Value
	local spawnRoom = workspaceService.CurrentRooms:FindFirstChild(tostring(latestVal + 1))
		or workspaceService.CurrentRooms:FindFirstChild(tostring(latestVal))

	if spawnRoom then
		if spawnRoom:FindFirstChild("RoomExit") then
			rebound.CFrame = spawnRoom.RoomExit.CFrame + heightOffset
		elseif spawnRoom:FindFirstChild("RoomEntrance") then
			rebound.CFrame = spawnRoom.RoomEntrance.CFrame + heightOffset
		end
	end

	task.wait(4)
	if workspaceService:FindFirstChild("SeekMovingNewClone") or workspaceService.CurrentRooms:FindFirstChild("50") then
		reboundContainer:Destroy()
		return
	end

	local okMove, moveSound = pcall(function()
		return makeCustomSound(
			"https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundMoving.mp3",
			"ReboundMoving"
		)
	end)
	if not okMove or not moveSound then
		moveSound = Instance.new("Sound")
		moveSound.SoundId = "rbxassetid://6963538865"
	end
	moveSound.Parent = rebound
	moveSound.Volume = 9
	moveSound:Play()

	local killedPlayer = false
	local raycastTriggered = false

	local function canSeePlayer(character, maxDist)
		if raycastTriggered or not character or not character:FindFirstChild("HumanoidRootPart") then
			return false
		end
		local origin = rebound.Position
		local direction = (character.HumanoidRootPart.Position - origin).Unit * maxDist
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { reboundContainer }

		local result = workspaceService:Raycast(origin, direction, params)
		if result and result.Instance and result.Instance:IsDescendantOf(character) then
			raycastTriggered = true
			return true
		end
		return false
	end

	-- Line-of-Sight & Proximity Shake Loop
	task.spawn(function()
		while rebound and rebound.Parent and not killedPlayer do
task.wait(0.2)
local char = localPlayer.Character
local isHiding = char and (char:GetAttribute("Hiding") == true or char:FindFirstChild("Hidden") ~= nil)
if char and not isHiding then
if canSeePlayer(char, 50) then
killedPlayer = true
moveSound:Stop()
playReboundJumpscare()
break
end
end
if char and char:FindFirstChild("HumanoidRootPart") then
if (rebound.Position - char.HumanoidRootPart.Position).Magnitude <= 80 then
shaker:ShakeOnce(9, 8, 0.1, 2, 1, 6)
end
end
end
end)
-- Find lowest loaded room so Rebound doesn't tween into unloaded rooms
local currentRooms = workspaceService.CurrentRooms
local minRoomNum = 0
for r = 0, latestVal + 1 do
if currentRooms:FindFirstChild(tostring(r)) then
minRoomNum = r
break
end
end
-- Rush backwards from LatestRoom + 1 down to the earliest loaded room, pausing 1s at every door
local secondsPerRoom = 1.5
local pauseAtDoor = 1
for roomIdx = latestVal + 1, minRoomNum, -1 do
if killedPlayer or workspaceService:FindFirstChild("SeekMovingNewClone") or currentRooms:FindFirstChild("50") then
break
end
local room = currentRooms:FindFirstChild(tostring(roomIdx))
if room then
setupRoomNodes(room)
local entrance = room:FindFirstChild("RoomEntrance")
if entrance then
local tween = tweenService:Create(
rebound,
TweenInfo.new(secondsPerRoom, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
{ CFrame = entrance.CFrame + heightOffset }
)
tween:Play()
tween.Completed:Wait()
-- Stop at every door for 1 second before moving to the next room
if not killedPlayer and roomIdx > minRoomNum then
task.wait(pauseAtDoor)
end
end
end
end
-- Despawn after finishing pass
moveSound:Stop()
rebound.Anchored = false
rebound.CanCollide = false
debris:AddItem(reboundContainer, 3)
end
-- 5. Main Rebound Sequence (Warning + Initial Pass + 3 Consecutive Door Rebounds)
local badgeAwarded = false
local function spawnRebound()
if workspaceService:FindFirstChild("SeekMovingNewClone") or workspaceService.CurrentRooms:FindFirstChild("50") then
warn("[Rebound] Cannot spawn during Seek chase or Door 50 Figure room.")
return
end
local cameraShaker = require(replicatedStorage.CameraShaker)
local currentCamera = workspaceService.CurrentCamera
local shaker = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCFrame)
currentCamera.CFrame = currentCamera.CFrame * shakeCFrame
end)
shaker:Start()
-- Warning scream + blue ColorCorrection tint
local okWarn, warnSound = pcall(function()
return makeCustomSound(
"https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/ReboundWarning.mp3",
"ReboundWarning"
)
end)
if not okWarn or not warnSound then
warnSound = Instance.new("Sound")
warnSound.SoundId = "rbxassetid://9043357758"
end
warnSound.Parent = workspaceService
warnSound.Volume = 3
warnSound:Play()
debris:AddItem(warnSound, 10)
local warnTint = Instance.new("ColorCorrectionEffect", lighting)
warnTint.Name = "Warn"
warnTint.TintColor = Color3.fromRGB(65, 138, 255)
warnTint.Saturation = -0.7
warnTint.Contrast = 0.2
debris:AddItem(warnTint, 24)
tweenService:Create(warnTint, TweenInfo.new(15), {
TintColor = Color3.fromRGB(255, 255, 255),
Saturation = 0,
Contrast = 0,
}):Play()
shaker:ShakeOnce(10, 3, 0.1, 6, 2, 0.5)
-- First pass immediately after warning
runReboundPass(shaker)
-- Rebound 3 more times every time a new door is opened
local reboundsLeft = 3
while reboundsLeft > 0 do
if workspaceService.CurrentRooms:FindFirstChild("50") then
break
end
replicatedStorage.GameData.LatestRoom.Changed:Wait()
reboundsLeft = reboundsLeft - 1
task.wait(2)
runReboundPass(shaker)
end
if not badgeAwarded then
badgeAwarded = true
createBadge("Out Of Many Rebounds", "Back for more!", "Encounter Rebound.", nil, "121233622730273")
end
end
-- Execute Rebound immediately when script is run
spawnRebound()
