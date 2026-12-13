---====== new guiding light music ======---
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local function applyGuidingLightMusic()
	local mainUI = playerGui:WaitForChild("MainUI", 10)
	if not mainUI then return end

	local initiator = mainUI:WaitForChild("Initiator", 10)
	local mainGame = initiator and initiator:WaitForChild("Main_Game", 10)
	local health = mainGame and mainGame:WaitForChild("Health", 10)
	local music = health and health:WaitForChild("Music", 10)
	local blueMusic = music and music:FindFirstChild("Blue")

	if blueMusic then
		blueMusic.SoundId = "rbxassetid://10472612727"
		blueMusic.Pitch = 0.55
	end
end

applyGuidingLightMusic()
---====== sprint ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Sprint.lua"))()
end)

---====== captions ======---
task.spawn(function()
--- represent captions
local function caption(text)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption(text, true)
end
--- alert people that hardcore has loaded
caption("Doors hardcore fixed by Noob_Playzz loaded!")

--- wait until room is changed
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()

--- display text
caption("Hardcore initiated")
task.wait(3)
caption("Made by noonie#0001 (Scripter) and Ping#1841 (Music composer and Modeler)")
task.wait(4)
--- random captions
local RANDOM_CAPTIONS = {
    "Have fun! (You won't)",
    "Five Nights at Freddy's, Is this where you want to be? I just don't get it!!! Why you want to stay?",
    "Extra help by RealCat",
    "Holy ####... Lois",
    "Do Not",
    "Extra help by realCat#3509",
    "Fuck L_0 all my homies hate L_0",
    "Who tf is joe???"
}

caption(RANDOM_CAPTIONS[math.random(#RANDOM_CAPTIONS)])
end)

---====== new seek and seek  chase music ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/New%20seek.lua"))()
end)

---====== new lighting, bulb sounds, and area titles ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/New%20lighting%20and%20area%20titles.lua"))()
end)

---====== new figure music ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/New%20figure%20music.lua"))()
end)

---====== Load A-90 and Dread only after the dark depths ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Dread%20and%20A-90%20spawning%20after%20the%20dark%20depths.lua"))()
end)
---====== define s_load ======---
local function s_Load(targetUrl)
    local ok, output = pcall(game.HttpGet, game, targetUrl)
    if not ok or type(output) ~= "string" or #output == 0 then
        return
    end
    local run = loadstring(output)
    if run then
        pcall(run)
    end
end

---====== load the entities ======---
task.spawn(function()
    while true do
        task.wait(math.random(6, 100))
        s_Load("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Shocker.lua")
    end
end)

task.spawn(function()
    while true do
        task.wait(179)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        s_Load("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Ripper.lua")
    end
end)

task.spawn(function()
    while true do
        task.wait(260)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        s_Load("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Rebound.lua")
    end
end)

task.spawn(function()
    while true do
        task.wait(275)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        s_Load("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Frostbite.lua")
    end
end)

task.spawn(function()
    while true do
        task.wait(385)
        s_Load("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Deer%20god.lua")
    end
end)

task.spawn(function()
    while true do
        task.wait(560)
        s_Load("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Silence.lua")
    end
end)

task.spawn(function()
    while true do
        task.wait(680)
        s_Load("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/A-60%20the%20multimonster.lua")
    end
end)

task.spawn(function()
    while true do
        task.wait(260)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        s_Load("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Cease.lua")
    end
end)

---====== custom paintings ======---
local replicatedStorage = game:GetService("ReplicatedStorage")

local v26 = {
  { "rbxassetid://11881132074", "Despair" },
  { "rbxassetid://11881132745", "Odd feline Specimen" },
  { "rbxassetid://11881654771", "A tryhard..." },
  { "rbxassetid://7084794697", "him." },
}

replicatedStorage.GameData.LatestRoom.Changed:Connect(function()
  local instance4 = workspace.CurrentRooms[replicatedStorage.GameData.LatestRoom.Value]
  local object, v27

  if instance4:FindFirstChild("Assets") then
    local list = {}
    local v28, v29 = instance4:FindFirstChild("Assets"):GetChildren()

    for _, value11 in next, v28, v29 do
      if value11.Name:find("Painting") then
        table.insert(list, value11)
      end
    end

    if #list > 0 then
      if list[#list] then
        object = list[#list]
      else
        object = list[1]
      end

      if object then
        if object:FindFirstChild("Canvas") then
          v27 = v26[math.random(1, #v26)]

          if object:FindFirstChild("InteractPrompt") then
            local fakeInteract = object:FindFirstChild("InteractPrompt"):Clone()
            fakeInteract.Name = "fakeInteract"
            fakeInteract.Parent = object

            object:FindFirstChild("InteractPrompt"):Destroy()
            fakeInteract.Triggered:Connect(function()
              firesignal(replicatedStorage.RemotesFolder.Caption.OnClientEvent, string.gsub(
                'This painting is titled "NAMEOFTHING"', "NAMEOFTHING", v27[2]
              ))
            end)
          end

          local surfaceGui = object:FindFirstChild("Canvas"):FindFirstChildOfClass("SurfaceGui")
          surfaceGui:FindFirstChildOfClass("ImageLabel").Image = v27[1]
        end
      end
    end
  end
end)
