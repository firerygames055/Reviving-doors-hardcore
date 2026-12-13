local TweenService = game:GetService("TweenService")
	local LocalPlayer = game.Players.LocalPlayer
	local UI = game.Players.LocalPlayer.PlayerGui.MainUI
	local Jumpscare_A90 = UI.Jumpscare.Jumpscare_A90
	local A90Module = UI.Initiator.Main_Game.RemoteListener.Modules.A90
	local MainGame = require(UI.Initiator.Main_Game)
	 Jumpscare_A90.Face.Image = "rbxassetid://18832945052"
	Jumpscare_A90.FaceAngry.Image = "rbxassetid://18832934306"
	
function DeathHint(args, Color) -- credits to Master Oogway in the kardin hong discord server
local func, setupval, getinfo, typeof, getgc, next = nil, debug.setupvalue or setupvalue, debug.getinfo or getinfo, typeof, getgc, next

for i,v in next, getgc(false) do
    if typeof(v) == "function" then
        local info = getinfo(v)
        if info.currentline == 54 and info.nups == 2 and info.is_vararg == 0 then
            func = v
            break
        end
    end
end

local function Hint(hints, type: string)
    setupval(func, 1, hints)
    if type ~= nil then
        setupval(func, 2, type)
    end
end

Hint({
unpack(args)
}, Color)
end
spawn(function()
require(game:GetService("Players").LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules.A90)(require(game:GetService("Players").LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game))
end)
spawn(function()
wait(2) -- dont know any other way
Survived = true
end)
repeat task.wait() until game:GetService("Players").LocalPlayer.PlayerGui.MainUI.Jumpscare.Jumpscare_A90.FaceAngry.Visible == true or Survived
if Survived then return end
local ReSt = game:GetService("ReplicatedStorage") 
 ReSt.GameStats["Player_".. game.Players.LocalPlayer.Name].Total.DeathCause.Value = "A-90"
 pcall(function()
  DeathHint({
  "Oh... Hello.",
  "I'm surprised you found this place...",
  "It's pretty tedious just to get here, last time I checked",
  "Anyways, what'd you die to?",
  "Oh that one...",
  "I hope that one isn't too confusing...",
  "All I'll let you know is that it starts attacking after room A-90.",
  "So, you could call it A-90.",
  "Anyways, I hope you don't mind trying again. It would be helpful.",
}, "Yellow")
end)
wait(1)
game.Players.LocalPlayer.Character.Humanoid:TakeDamage(40)
