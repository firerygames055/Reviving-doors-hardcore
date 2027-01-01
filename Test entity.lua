game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
---====== Load Spawner ======---
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()

---====== Create Entity ======---
local EntityConfig = {
	Model = "rbxassetid://12812414270",
	CustomName = "Test entity",

	Speed = 60,
	DelayTime = 5,
	HeightOffset = 0,
	BackwardsMovement = true,

	Rebounding = {
		Enabled = false,
		Min = 1,
		Max = 1,
		Delay = 0,
	},

	FlickerLights = { true, 5 },
	BreakLights = false,
	CamShake = { false, { 5, 15, 0.1, 1 }, 100 },

	CanKill = false,
	KillRange = 50,
	DieOnLook = false,
	NoHiding = false,

	Jumpscare = {
		false,
		{
			Image1 = "rbxassetid://0",
			Image2 = "rbxassetid://0",
			Sound1 = { "0", { Volume = 1 } },
			Sound2 = { "0", { Volume = 2 } },
			Tease = { false, Min = 1, Max = 3 },
			Flashing = { true, Color3.fromRGB(255, 0, 0) },
			Shake = true,
		},
	},

	Color = "Blue",
	CustomDialog = {
		"You died to EntityName...",
		"Add your death hint lines here.",
	},
}

---====== Safe Check ======---
local entity = Spawner.createEntity(EntityConfig)
if not entity then
	warn("Failed to create entity")
	return
end

---====== Advanced Debug ======---
entity.Debug.OnEntitySpawned = function()
require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Please wait testing new light flicker sounds...",true)
end

entity.Debug.OnEntityStartMoving = function()
	print("Entity has started moving!")
end

entity.Debug.OnEntityEnteredRoom = function(room)
	print("Entity has entered room:", room.Name)
end

entity.Debug.OnEntityFinishedRebound = function()
	print("Entity has finished rebound!")
end

entity.Debug.OnLookAtEntity = function()
	print("Player has looked at entity!")
end

entity.Debug.OnDeath = function()
	print("Player has died to entity!")
end

entity.Debug.OnEntityDespawned = function()
require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("New light flicker sounds applied..",true)
end

---====== Run Entity ======---
task.spawn(Spawner.runEntity, entity)
