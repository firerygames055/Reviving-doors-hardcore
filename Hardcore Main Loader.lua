--- please don't skid or steal the script
--- I worked hard on this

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
    "Five night at freddy's. How would it be?",
    "Extra help by RealCat",
    "Holy ####... Lois",
}

caption(RANDOM_CAPTIONS[math.random(#RANDOM_CAPTIONS)])
end)

---====== new seek chase music ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/New%20seek.lua"))()
end)

---====== new lighting and bulb sounds ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/New%20lighting%20and%20sounds.lua"))()
end)

---====== new figure music and area titles ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/New%20figure%20music%20and%20area%20titles.lua"))()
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

