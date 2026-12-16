---====== DOORS HARDCORE MODIFIED ENTITY SPAWNER ======---
local Players            = game:GetService("Players")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local RunService         = game:GetService("RunService")
local TweenService       = game:GetService("TweenService")
local CollectionService  = game:GetService("CollectionService")
local CoreGui            = game:GetService("CoreGui")

loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Functions.lua"))()

local ROOT = "https://github.com/RegularVynixu/DOORS-Entity-Spawner-V2/raw/main"

local LocalPlayer = Players.LocalPlayer
local Character   = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid    = Character:WaitForChild("Humanoid")
local RootPart    = Character.PrimaryPart or Character:FindFirstChildWhichIsA("BasePart", true)
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")
local Camera      = workspace.CurrentCamera

local Remotes       = ReplicatedStorage:WaitForChild("RemotesFolder")
local GameStats     = ReplicatedStorage:WaitForChild("GameStats")
local CurrentRooms  = workspace:WaitForChild("CurrentRooms")

local Assets = {
    Repentance = LoadCustomInstance(ROOT .. "/Assets/Repentance.rbxm"),
    Earthquake = LoadCustomInstance(ROOT .. "/Assets/Earthquake.rbxm"),
}

local Modules = {
    Module_Events = require(ReplicatedStorage.ModulesClient.Module_Events),
    Main_Game     = require(PlayerGui.MainUI.Initiator.Main_Game),
}

local Storage = {
    Ambient = {},
    DeathTypes = { ["Yellow"] = {"yellow","curious"}, ["Blue"] = {"blue","guiding"} },
    CrucifixTypes = {
        ["guiding"] = { Color = Color3.fromRGB(137, 207, 255) },
        ["curious"] = { Color = Color3.fromRGB(255, 227, 137) },
    },
}

local CONST = {
    BASE_ENTITY_SPEED = 65,
    ATTR = {
        ENTITY = {
            Running = false, CustomEntity = true, Paused = false,
            BeingBanished = false, Despawning = false, Damage = true,
            LastEnteredRoom = -1,
        },
        PLAYER = { SpawnProtection = 5 },
    },
}

local LastRespawn = tick()

-- // Flat-config defaults (old layout) // --
local DefaultConfig = {
    -- Identity
    Model        = "https://github.com/RegularVynixu/Utilities/raw/refs/heads/main/Doors/Entity%20Spawner/Assets/Entities/Rush.rbxm",
    CustomName   = nil,
    HeightOffset = 0,

    -- Movement
    Speed             = 100,   -- 100 = base (65 studs/s)
    DelayTime         = 2,
    BackwardsMovement = false,

    -- Lights / FX
    FlickerLights = { true, 1 },   -- { enabled, duration }
    BreakLights   = true,
    RepairLights  = false,
    Earthquake    = true,
    CamShake      = { true, { 1.5, 20, 0.1, 1 }, 100 }, -- { enabled, values, range }

    -- Damage
    CanKill              = true,
    KillRange            = 40,
    DamageAmount         = 125,
    DamageIgnoreHiding   = false,

    -- Rebound / cycles
    Cycles       = { Min = 1, Max = 1, WaitTime = 2 },
    ReboundType  = "Ambush", -- "Ambush" | "Blitz"
    ReboundDelay = 2,

    -- Crucifix
    CrucifixEnabled = true,
    CrucifixRange   = 40,
    CrucifixType    = "Guiding", -- "Guiding" | "Curious"
    CrucifixResist  = false,

    -- Death
    DeathType  = "Guiding",
    DeathHints = {},
    DeathCause = "",

    -- Special
    Jumpscare          = { false, {} },
    RUNFORYOURDARNLIFE = false,
    CustomDialog       = {},
}

local Module = { ActiveEntities = {} }
local Spawner = {}

-- // Helpers // --

local function CloneTable(tbl)
    local new = {}
    for k, v in next, tbl do
        new[k] = (typeof(v) == "table") and CloneTable(v) or v
    end
    return new
end

local function GetCurrentRoom(latest)
    if latest then
        return CurrentRooms:GetChildren()[#CurrentRooms:GetChildren()]
    end
    return CurrentRooms:FindFirstChild(LocalPlayer:GetAttribute("CurrentRoom"))
end

local function GetRoomAtPoint(vec)
    local whitelist = {}
    for _, room in next, CurrentRooms:GetChildren() do
        local p = room:FindFirstChild(room.Name)
        if p then whitelist[#whitelist+1] = p end
    end
    if #whitelist == 0 then return end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = whitelist
    params.CollisionGroup = "BaseCheck"

    local result = workspace:Raycast(vec, Vector3.new(0, -100, 0), params)
    if result then
        for _, room in next, CurrentRooms:GetChildren() do
            if result.Instance.Parent == room then return room end
        end
    end
end

local function FixRoomLights(room)
    local roomEntrance = room:FindFirstChild("RoomEntrance")
    if not roomEntrance then return end

    for _, c in next, Camera:GetChildren() do
        if c.Name == "Piece" then c:Destroy() end
    end

    Modules.Module_Events.toggle(room, true, Storage.Ambient[room])

    local stuff = {}
    for _, d in next, room:GetDescendants() do
        if d:IsA("Model") and (d.Name == "LightStand" or d.Name == "Chandelier") then
            table.insert(stuff, d)
        end
    end

    local rng = Random.new(tick())
    for _, v in next, stuff do
        if v:GetAttribute("Shattered") then
            local r1 = rng:NextInteger(-10,10)/50
            local r2 = rng:NextInteger(5,20)/100
            task.delay((roomEntrance.Position - v.PrimaryPart.Position).Magnitude/150 + r1, function()
                local neon = v:FindFirstChild("Neon", true)
                for _, d in next, v:GetDescendants() do
                    if d:IsA("Light") then
                        TweenService:Create(d, TweenInfo.new(r2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                            Brightness = d:GetAttribute("OGBrightness"),
                        }):Play()
                    elseif d:IsA("Sound") then
                        TweenService:Create(d, TweenInfo.new(r2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                            Volume = d:GetAttribute("OGVolume"),
                        }):Play()
                    end
                end
                if neon then
                    neon.Transparency = 0.9
                    neon.Material = Enum.Material.Neon
                    TweenService:Create(neon, TweenInfo.new(r2, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
                        Transparency = 0.2,
                    }):Play()
                    task.wait(r2)
                end
                v:SetAttribute("Shattered", nil)
            end)
        end
    end
end

local function HasEquipped(name)
    local tool = Character:FindFirstChildOfClass("Tool")
    if tool and (tool.Name == name or tool:HasTag(name)) then
        return true, tool
    end
    return false
end

local function IsPlayerProtected()
    return (tick() - LastRespawn) <= LocalPlayer:GetAttribute("SpawnProtection")
end

local function Earthquake()
    Modules.Main_Game.camShaker:ShakeOnce(4, 12, 1, 5)
    Modules.Main_Game.camShaker:ShakeOnce(10, 2, 3, 3)
    Assets.Earthquake.SoundEarthquake:Play()
    local v5 = CollectionService:GetTagged("PartCeiling")
    local v6 = {}
    for _, v7 in v5 do
        local v8 = v7.Size.Magnitude * 0.7
        local v9 = math.clamp(v8, 0, 150)
        for _, v10 in Assets.Earthquake.Particles:GetChildren() do
            local v11 = v10:Clone()
            v11.Parent = v7
            v11:Emit(v9 / 10)
            v11.Enabled = true
            table.insert(v6, v11)
        end
    end
    task.wait(4)
    for _, v12 in v6 do v12.Enabled = false end
end

-- // V2-style entity model setup // --

local function PrepareEntityModel(config)
    local entityModel = LoadCustomInstance(config.Model)
    if typeof(entityModel) ~= "Instance" or entityModel.ClassName ~= "Model" then
        return nil
    end

    local rootPart = entityModel.PrimaryPart or entityModel:FindFirstChildWhichIsA("BasePart", true)
    if not rootPart then return nil end

    rootPart.Anchored = true
    entityModel.PrimaryPart = rootPart

    if config.CustomName and config.CustomName ~= "" then
        entityModel.Name = config.CustomName
    end

    for attr, val in next, CONST.ATTR.ENTITY do
        entityModel:SetAttribute(attr, val)
    end

    local c = Instance.new("Configuration")
    c.Name = "RoomsEntered"
    c.Parent = entityModel

    return entityModel
end

-- // Flat -> V2-shape config conversion // --

local function BuildV2Config(flat)
    local reboundingEnabled = flat.Cycles and flat.Cycles.Max > 1
    return {
        Entity = {
            Name         = flat.CustomName or "Custom Entity",
            Asset        = flat.Model,
            HeightOffset = flat.HeightOffset or 0,
        },
        Movement = {
            Speed    = flat.Speed or 100,
            Delay    = flat.DelayTime or 2,
            Reversed = flat.BackwardsMovement or false,
        },
        Damage = {
            Enabled      = flat.CanKill,
            Range        = flat.KillRange or 40,
            Amount       = flat.DamageAmount or 125,
            IgnoreHiding = flat.DamageIgnoreHiding or flat.RUNFORYOURDARNLIFE or false,
        },
        Rebounding = {
            Enabled = reboundingEnabled,
            Type    = flat.ReboundType or "Ambush",
            Min     = (flat.Cycles and flat.Cycles.Max > 1) and math.max(flat.Cycles.Min, 1) or 0,
            Max     = (flat.Cycles and flat.Cycles.Max > 1) and flat.Cycles.Max or 0,
            Delay   = flat.ReboundDelay or (flat.Cycles and flat.Cycles.WaitTime) or 2,
        },
        Lights = {
            Flicker = { Enabled = flat.FlickerLights and flat.FlickerLights[1] or false,
                        Duration = flat.FlickerLights and flat.FlickerLights[2] or 1 },
            Shatter = flat.BreakLights,
            Repair  = flat.RepairLights,
        },
        Earthquake = { Enabled = flat.Earthquake },
        CameraShake = {
            Enabled = flat.CamShake and flat.CamShake[1] or false,
            Values  = flat.CamShake and flat.CamShake[2] or {1.5,20,0.1,1},
            Range   = flat.CamShake and flat.CamShake[3] or 100,
        },
        Crucifixion = {
            Type    = flat.CrucifixType or "Guiding",
            Enabled = flat.CrucifixEnabled,
            Range   = flat.CrucifixRange or 40,
            Resist  = flat.CrucifixResist or false,
            Break   = true,
        },
        Death = {
            Type  = flat.DeathType or "Guiding",
            Hints = flat.DeathHints or {},
            Cause = flat.DeathCause or "",
        },
    }
end

-- // Damage (V2 logic, but triggers old jumpscare if set) // --

local function DamagePlayer(entity, flat, v2)
    if Humanoid.Health <= 0 or IsPlayerProtected() then return end

    local newHealth = math.clamp(Humanoid.Health - v2.Damage.Amount, 0, Humanoid.MaxHealth)
    Humanoid.Health = newHealth
    task.spawn(entity.RunCallback, entity, "OnDamagePlayer", newHealth)

    if newHealth == 0 then
        if flat.Jumpscare and flat.Jumpscare[1] then
            Spawner.runJumpscare(flat.Jumpscare[2])
        end

        if #v2.Death.Hints > 0 then
            PlayerGui.MainUI.Death:GetPropertyChangedSignal("Visible"):Wait()
            local colour
            for name, values in next, Storage.DeathTypes do
                if table.find(values, v2.Death.Type:lower()) then colour = name end
            end
            if not colour then colour = "Blue" end
            if firesignal then
                firesignal(Remotes.DeathHint.OnClientEvent, v2.Death.Hints, colour)
            end
        end

        local cause = v2.Death.Cause
        if typeof(cause) ~= "string" or cause == "" then
            cause = v2.Entity.Name
        end
        GameStats["Player_"..LocalPlayer.Name].Total.DeathCause.Value = cause
    end
end

-- // Crucifix (V2 logic) // --

local function CrucifixEntity(entity)
    local model  = entity.Model
    local v2     = entity.V2Config
    local resist = v2.Crucifixion.Resist
    local entityPivot = model:GetPivot()

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {Character, model}
    local result = workspace:Raycast(entityPivot.Position, Vector3.new(0,-1000,0), params)
    if not result then return end

    model:SetAttribute("BeingBanished", true)

    local MainGame  = require(PlayerGui.MainUI.Initiator.Main_Game)
    local CamShaker = MainGame.camShaker
    local TheShake  = CamShaker:StartShake(5, 20, 2, Vector3.zero)

    local Repentance  = Assets.Repentance:Clone()
    local Crucifix    = Repentance.Crucifix
    local Handle      = Crucifix.Handle
    local Pentagram   = Repentance.Pentagram
    local EntityPart  = Repentance.Entity
    local Sound       = Handle[resist and "SoundFail" or "Sound"]

    Repentance:PivotTo(CFrame.new(result.Position))
    Crucifix:PivotTo(Character:GetPivot())
    EntityPart.CFrame = entityPivot
    Repentance.Parent = workspace
    Sound:Play()

    local function waitUntil(t)
        repeat RunService.RenderStepped:Wait() until Sound.TimePosition >= t
    end

    local function fadeOut()
        for _, v in Pentagram:GetChildren() do
            if v.Name == "BeamFlat" then
                task.delay(v:GetAttribute("Delay") or 0, function()
                    TweenService:Create(v, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
                        {Brightness = 0}):Play()
                end)
            elseif v.Name == "BeamChain" then
                TweenService:Create(v, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
                    {Brightness = 0}):Play()
            end
        end
    end

    local Color = Storage.CrucifixTypes[v2.Crucifixion.Type:lower()].Color
    for _, v in next, Repentance:QueryDescendants(".GiveMeColor") do
        if v:IsA("Light") or v:IsA("BasePart") then
            v.Color = Color
        elseif v:IsA("ParticleEmitter") or v:IsA("Beam") then
            v.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color),
                ColorSequenceKeypoint.new(1, Color),
            })
        end
    end

    task.spawn(function()
        if not resist then
            while EntityPart.Parent do
                model:PivotTo(EntityPart.CFrame)
                RunService.RenderStepped:Wait()
            end
            model:Destroy()
        end
    end)

    TweenService:Create(Pentagram.Circle,
        TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
        {CFrame = Pentagram.Circle.CFrame - Vector3.new(0,25,0)}):Play()
    task.delay(2, Pentagram.Circle.Destroy, Pentagram.Circle)

    Handle.BodyPosition.Position = (Character:GetPivot() * CFrame.new(1,4,-6)).Position
    TweenService:Create(Handle.BodyAngularVelocity,
        TweenInfo.new(4, Enum.EasingStyle.Cubic, Enum.EasingDirection.In),
        {AngularVelocity = Vector3.new(0,40,0)}):Play()

    task.delay(3, function()
        for _, shard in next, Handle.Shards:GetChildren() do
            shard.CollisionGroup = "NoPlayer"
            shard.CanCollide = true
            shard.Weld:Destroy()
            shard.AssemblyAngularVelocity = Vector3.zero
        end
    end)

    if not resist then
        TweenService:Create(EntityPart,
            TweenInfo.new(3, Enum.EasingStyle.Elastic, Enum.EasingDirection.In),
            {CFrame = EntityPart.CFrame + Vector3.new(0,2,0)}):Play()
    end

    task.spawn(function()
        waitUntil(2.625)
        TweenService:Create(Pentagram.Base.LightAttach.LightBright,
            TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
            {Brightness = 5, Range = 40}):Play()
        TweenService:Create(Handle.Light,
            TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
            {Brightness = 11.25, Range = 30}):Play()
        task.wait(1.5)
        TweenService:Create(Pentagram.Base.LightAttach.LightBright,
            TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
            {Brightness = 0, Range = 0}):Play()
        TweenService:Create(Handle.Light,
            TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
            {Brightness = 0, Range = 0}):Play()
        if not resist then
            TweenService:Create(Handle.Light,
                TweenInfo.new(1, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
                {Brightness = 15, Range = 40}):Play()
            TheShake:StartFadeOut(3)
            fadeOut()
            TweenService:Create(Handle.BodyAngularVelocity,
                TweenInfo.new(3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
                {AngularVelocity = Vector3.zero}):Play()
        end
    end)

    if not resist then
        waitUntil(2.5)
        TweenService:Create(EntityPart,
            TweenInfo.new(3, Enum.EasingStyle.Back, Enum.EasingDirection.In),
            {CFrame = EntityPart.CFrame - Vector3.new(0,50,0)}):Play()
        for _, s in next, model:QueryDescendants("Sound") do
            if s:GetAttribute("VolumeIgnore") then continue end
            TweenService:Create(s, TweenInfo.new(3, Enum.EasingStyle.Back, Enum.EasingDirection.In),
                {Volume = 0}):Play()
        end
        waitUntil(6.75)
    else
        waitUntil(4)
        TweenService:Create(Handle.BodyAngularVelocity,
            TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
            {AngularVelocity = Vector3.zero}):Play()
        TweenService:Create(Pentagram.Base.LightAttach.LightBright,
            TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
            {Brightness = 0, Range = 0, Color = Color3.fromRGB(255,116,130)}):Play()
        TweenService:Create(Handle.Light,
            TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut),
            {Brightness = 0, Range = 0, Color = Color3.fromRGB(255,116,130)}):Play()
        TheShake:StartFadeOut(3)
        task.spawn(function()
            local color = Instance.new("Color3Value")
            color.Value = Color3.fromRGB(137,207,255)
            local tween = TweenService:Create(color, TweenInfo.new(0.5, Enum.EasingStyle.Sine),
                {Value = Color3.fromRGB(255,116,130)})
            tween:Play()
            while tween.PlaybackState == Enum.PlaybackState.Playing do
                for _, d in next, Repentance:GetDescendants() do
                    if d.ClassName == "Beam" then
                        d.Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, color.Value),
                            ColorSequenceKeypoint.new(1, color.Value),
                        })
                    elseif d.Name == "Glow" then
                        d.Color = color.Value
                    end
                end
                task.wait()
            end
        end)
        waitUntil(9.625)
    end

    TweenService:Create(Handle.Glow, TweenInfo.new(1), {Size = Handle.Glow.Size*3, Transparency = 1}):Play()
    TweenService:Create(Pentagram.Base.LightAttach.LightBright, TweenInfo.new(1), {Brightness = 0, Range = 0}):Play()
    TweenService:Create(Handle.Light, TweenInfo.new(1), {Brightness = 0, Range = 0}):Play()

    if not resist then
        Handle.ExplodeParticle:Emit(math.random(20,30))
        CamShaker:ShakeOnce(7.5, 7.5, 0.25, 1.5)
    else
        model:SetAttribute("BeingBanished", false)
        model:SetAttribute("Paused", false)
        fadeOut()
    end

    task.delay(5, Repentance.Destroy, Repentance)
end

-- // Nodes // --

local function GetNodesFromRoom(room, reversed)
    local nodes = {}
    local roomEntrance = room:FindFirstChild("RoomEntrance")
    if roomEntrance then
        local n = roomEntrance:Clone()
        n.Name = "0"
        n.CFrame -= Vector3.new(0,3,0)
        nodes[1] = n
    end
    local nodesFolder = room:FindFirstChild("PathfindNodes")
    if nodesFolder then
        for _, n in next, nodesFolder:GetChildren() do nodes[#nodes+1] = n end
    end
    local roomExit = room:FindFirstChild("RoomExit")
    if roomExit then
        local index = #nodes + 1
        local n = roomExit:Clone()
        n.Name = index
        n.CFrame -= Vector3.new(0,3,0)
        nodes[index] = n
    end
    table.sort(nodes, function(a,b)
        if reversed then return tonumber(a.Name) > tonumber(b.Name)
        else return tonumber(a.Name) < tonumber(b.Name) end
    end)
    return nodes
end

local function GetPathfindNodesAmbush(v2)
    local pathfindNodes = {}
    local rooms = CurrentRooms:GetChildren()
    if v2.Movement.Reversed == false then
        for i = 1, #rooms do
            for _, node in next, GetNodesFromRoom(rooms[i], false) do
                pathfindNodes[#pathfindNodes+1] = node
            end
        end
    else
        for i = #rooms, 1, -1 do
            for _, node in next, GetNodesFromRoom(rooms[i], true) do
                pathfindNodes[#pathfindNodes+1] = node
            end
        end
    end
    return pathfindNodes
end

local function GetPathfindNodesBlitz(v2)
    local nodesToCurrent, nodesToEnd = {}, {}
    local currentRoomIndex = LocalPlayer:GetAttribute("CurrentRoom")
    local rooms = CurrentRooms:GetChildren()
    if v2.Movement.Reversed == false then
        for _, room in next, rooms do
            local roomNodes = GetNodesFromRoom(room, false)
            local roomIndex = tonumber(room.Name)
            for _, node in next, roomNodes do
                if roomIndex <= currentRoomIndex then nodesToCurrent[#nodesToCurrent+1] = node
                else nodesToEnd[#nodesToEnd+1] = node end
            end
        end
    else
        for i = #rooms, 1, -1 do
            local room = rooms[i]
            local roomNodes = GetNodesFromRoom(room, true)
            local roomIndex = tonumber(room.Name)
            for _, node in next, roomNodes do
                if roomIndex >= currentRoomIndex then nodesToCurrent[#nodesToCurrent+1] = node
                else nodesToEnd[#nodesToEnd+1] = node end
            end
        end
    end
    return nodesToCurrent, nodesToEnd
end

local function EntityMoveTo(model, cframe, speed)
    local reached = false
    local connection
    connection = RunService.Stepped:Connect(function(_, step)
        if not model:GetAttribute("Paused") then
            local pivot = model:GetPivot()
            local difference = cframe.Position - pivot.Position
            local unit = difference.Unit
            local magnitude = difference.Magnitude
            if magnitude > 0.1 then
                model:PivotTo(pivot + unit * math.min(step * speed, magnitude))
            else
                connection:Disconnect()
                reached = true
            end
        end
    end)
    repeat RunService.Stepped:Wait() until reached
end

-- // Public: createEntity (flat config) // --

Spawner.createEntity = function(config)
    -- Merge flat defaults
    for k, v in next, DefaultConfig do
        if config[k] == nil then
            config[k] = (typeof(v) == "table") and CloneTable(v) or v
        end
    end

    -- RUNFORYOURDARNLIFE special-case
    if config.Model == "12262883448" or config.Model == "rbxassetid://12262883448" then
        config.RUNFORYOURDARNLIFE = true
    end
    if config.RUNFORYOURDARNLIFE then
        config.DamageIgnoreHiding = true
    end

    -- Scale speed to V2's base
    local rawSpeed = config.Speed or 100
    config.Speed = CONST.BASE_ENTITY_SPEED / 100 * rawSpeed

    local entityModel = PrepareEntityModel(config)
    if not entityModel then
        warn("[Spawner] Failed to load entity model:", config.Model)
        return
    end

    local v2 = BuildV2Config(config)
    v2.Movement.Speed = config.Speed  -- use already-scaled value

    local entityTable = {
        Model = entityModel,
        Config = config,
        V2Config = v2,
        Debug = {
            OnEntitySpawned         = function() end,
            OnEntityDespawned       = function() end,
            OnEntityStartMoving     = function() end,
            OnEntityFinishedRebound = function() end,
            OnEntityEnteredRoom     = function() end,
            OnLookAtEntity          = function() end,
            OnReachNode             = function() end,
            OnRebounding            = function() end,
            OnDespawning            = function() end,
            OnDamagePlayer          = function() end,
            OnDeath                 = function() end,
            CrucifixionOverwrite    = nil,
        },
        Connections = {},
        RunCallback = function(self, key, ...)
            local cb = self.Debug[key]
            if typeof(cb) == "function" then
                local ok, err = pcall(cb, ...)
                if not ok then
                    warn("[Spawner] callback error in", key, ":", err)
                end
            end
        end,
        IsAlive = function(self)
            return self.Model and self.Model.Parent ~= nil
        end,
        Pause = function(self)
            if self:IsAlive() then self.Model:SetAttribute("Paused", true) end
        end,
        Resume = function(self)
            if self:IsAlive() then self.Model:SetAttribute("Paused", false) end
        end,
        Despawn = function(self)
            if self:IsAlive() then
                self.Model:Destroy()
                local i = table.find(Module.ActiveEntities, self)
                if i then table.remove(Module.ActiveEntities, i) end
                task.spawn(self.RunCallback, self, "OnEntityDespawned")
            end
        end,
        Run = function(self)
            Spawner.runEntity(self)
        end,
    }
    return entityTable
end

-- // Public: runEntity (V2 logic) // --

Spawner.runEntity = function(entity)
    local model  = entity.Model
    local flat   = entity.Config
    local v2     = entity.V2Config
    local debug  = entity.Debug

    if model:GetAttribute("Running") then return end
    model:SetAttribute("Running", true)
    Module.ActiveEntities[#Module.ActiveEntities+1] = entity

    -- Spawn point
    local spawnPoint
    do
        local rooms = CurrentRooms:GetChildren()
        if v2.Movement.Reversed then
            spawnPoint = rooms[#rooms] and rooms[#rooms]:FindFirstChild("RoomExit")
        else
            spawnPoint = rooms[1] and rooms[1]:FindFirstChild("RoomEntrance")
        end
    end
    if not spawnPoint then
        warn("[Spawner] Failed to find spawn point for", v2.Entity.Name)
        return
    end

    model:PivotTo(spawnPoint.CFrame + Vector3.new(0, v2.Entity.HeightOffset, 0))
    model.Parent = workspace
    task.spawn(entity.RunCallback, entity, "OnEntitySpawned")

    local currentRoom = GetCurrentRoom(false)
    if currentRoom then
        if v2.Lights.Flicker.Enabled then
            Modules.Module_Events.flicker(currentRoom, v2.Lights.Flicker.Duration)
        end
        if v2.Earthquake.Enabled then
            task.spawn(Earthquake)
        end
    end

    task.wait(v2.Movement.Delay)

    -- Movement / detection loop
    task.spawn(entity.RunCallback, entity, "OnEntityStartMoving")
    task.spawn(function()
        while entity:IsAlive() and task.wait() do
            if model:GetAttribute("Paused") then continue end

            local origin = model:GetPivot().Position
            local charOrigin = RootPart.Position

            -- In sight
            local inSight = false
            if (charOrigin - origin).Magnitude <= v2.Damage.Range then
                local params = RaycastParams.new()
                params.FilterType = Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances = {Character, model, CollectionService:GetTagged("HidingSpot")}
                inSight = workspace:Raycast(origin, charOrigin - origin, params) == nil
            end

            -- Look detection
            if Humanoid.Health > 0 then
                local _, isVisible = Camera:WorldToViewportPoint(origin)
                if isVisible then
                    task.spawn(entity.RunCallback, entity, "OnLookAtEntity", inSight)
                end
            end

            -- Room detection
            do
                local room = GetRoomAtPoint(origin)
                if room then
                    local index = tonumber(room.Name)
                    if index and index >= 0 and index ~= model:GetAttribute("LastEnteredRoom") then
                        model:SetAttribute("LastEnteredRoom", index)
                        local roomsEntered = model:FindFirstChild("RoomsEntered")
                        if roomsEntered then
                            local firstTime = roomsEntered:GetAttribute(room.Name) == nil
                            task.spawn(entity.RunCallback, entity, "OnEntityEnteredRoom", room, firstTime)
                            if firstTime then
                                roomsEntered:SetAttribute(room.Name, true)
                            end
                            local latestRoom = GetCurrentRoom(true)
                            if room ~= latestRoom then
                                if v2.Lights.Shatter then
                                    Modules.Module_Events.shatter(room)
                                elseif v2.Lights.Repair then
                                    FixRoomLights(room)
                                end
                            end
                        end
                    end
                end
            end

            -- Crucifix
            local usedCrucifix = false
            do
                local cru = v2.Crucifixion
                if cru.Enabled and cru.Range > 0
                    and (charOrigin - origin).Magnitude <= cru.Range
                    and inSight then
                    local hasTool, tool = HasEquipped("Crucifix")
                    if hasTool and tool and not model:GetAttribute("BeingBanished") then
                        if typeof(debug.CrucifixionOverwrite) == "function" then
                            entity:RunCallback("CrucifixionOverwrite")
                        else
                            tool:Destroy()
                            model:SetAttribute("Paused", true)
                            task.spawn(CrucifixEntity, entity)
                        end
                        usedCrucifix = true
                    end
                end
            end

            -- Damage
            if not model:GetAttribute("Paused") and not usedCrucifix then
                local dmg = v2.Damage
                if dmg.Enabled and dmg.Range > 0
                    and Humanoid.Health > 0
                    and (not Character:GetAttribute("Hiding") or dmg.IgnoreHiding)
                    and model:GetAttribute("Damage")
                    and not model:GetAttribute("BeingBanished")
                    and (charOrigin - origin).Magnitude <= dmg.Range
                    and inSight then
                    model:SetAttribute("Damage", false)
                    DamagePlayer(entity, flat, v2)
                end
            end

            -- Camera shake
            do
                local cs = v2.CameraShake
                if cs.Enabled then
                    local mag = (charOrigin - origin).Magnitude
                    if mag <= cs.Range then
                        local cloned = {}
                        for i, v in next, cs.Values do cloned[i] = v end
                        cloned[1] = cs.Values[1] / cs.Range * (cs.Range - mag)
                        cloned[2] = cs.Values[2] / cs.Range * (cs.Range - mag)
                        Modules.Main_Game.camShaker:ShakeOnce(table.unpack(cloned))
                    end
                end
            end
        end
    end)

    -- Pathfinding
    task.spawn(function()
        local reboundType = v2.Rebounding.Type:upper()
        if reboundType == "AMBUSH" then
            local pathfindNodes = GetPathfindNodesAmbush(v2)
            for _, v in next, pathfindNodes do
                local cframe = v.CFrame + Vector3.new(0, 3 + v2.Entity.HeightOffset, 0)
                EntityMoveTo(model, cframe, v2.Movement.Speed)
                task.spawn(entity.RunCallback, entity, "OnReachNode", v)
            end

            if v2.Rebounding.Enabled then
                local reboundsCount = math.random(v2.Rebounding.Min, v2.Rebounding.Max)
                for i = 1, reboundsCount do
                    task.wait(v2.Rebounding.Delay)
                    model:SetAttribute("Damage", true)
                    task.spawn(entity.RunCallback, entity, "OnRebounding", true)
                    for idx = #pathfindNodes, 1, -1 do
                        local v = pathfindNodes[idx]
                        local cframe = v.CFrame + Vector3.new(0, 3 + v2.Entity.HeightOffset, 0)
                        EntityMoveTo(model, cframe, v2.Movement.Speed)
                        task.spawn(entity.RunCallback, entity, "OnReachNode", v)
                    end
                    task.spawn(entity.RunCallback, entity, "OnRebounding", false)
                    task.wait(v2.Rebounding.Delay)
                    model:SetAttribute("Damage", true)
                    task.spawn(entity.RunCallback, entity, "OnRebounding", true)
                    pathfindNodes = GetPathfindNodesAmbush(v2)
                    for _, v in next, pathfindNodes do
                        local cframe = v.CFrame + Vector3.new(0, 3 + v2.Entity.HeightOffset, 0)
                        EntityMoveTo(model, cframe, v2.Movement.Speed)
                        task.spawn(entity.RunCallback, entity, "OnReachNode", v)
                    end
                    task.spawn(entity.RunCallback, entity, "OnRebounding", false)
                    if i < reboundsCount then
                        task.wait(v2.Rebounding.Delay)
                    end
                end
            end
        elseif reboundType == "BLITZ" then
            local nodesToCurrent = GetPathfindNodesBlitz(v2)
            for _, n in next, nodesToCurrent do
                local cframe = n.CFrame + Vector3.new(0, 3 + v2.Entity.HeightOffset, 0)
                EntityMoveTo(model, cframe, v2.Movement.Speed)
                task.spawn(entity.RunCallback, entity, "OnReachNode", n)
            end
            if v2.Rebounding.Enabled then
                local currentRoom = GetCurrentRoom(false)
                if currentRoom then
                    local roomNodes = GetNodesFromRoom(currentRoom, v2.Movement.Reversed)
                    if #roomNodes > 1 then
                        local randomNode
                        if v2.Movement.Reversed == false then
                            randomNode = roomNodes[math.random(1, #roomNodes-1)]
                        else
                            randomNode = roomNodes[math.random(2, #roomNodes)]
                        end
                        if randomNode then
                            for _ = 1, math.random(v2.Rebounding.Min, v2.Rebounding.Max) do
                                model:SetAttribute("Damage", true)
                                task.spawn(entity.RunCallback, entity, "OnRebounding", true)
                                local nodeIndex = tonumber(randomNode.Name)
                                for i = #roomNodes, nodeIndex, -1 do
                                    local cframe = roomNodes[math.clamp(i,1,#roomNodes)].CFrame
                                        + Vector3.new(0, 3 + v2.Entity.HeightOffset, 0)
                                    EntityMoveTo(model, cframe, v2.Movement.Speed)
                                    task.spawn(entity.RunCallback, entity, "OnReachNode", roomNodes[i])
                                end
                                task.wait(v2.Rebounding.Delay)
                                model:SetAttribute("Damage", true)
                                task.spawn(entity.RunCallback, entity, "OnRebounding", false)
                                for i = nodeIndex, #roomNodes do
                                    local cframe = roomNodes[math.clamp(i,1,#roomNodes)].CFrame
                                        + Vector3.new(0, 3 + v2.Entity.HeightOffset, 0)
                                    EntityMoveTo(model, cframe, v2.Movement.Speed)
                                    task.spawn(entity.RunCallback, entity, "OnReachNode", roomNodes[i])
                                end
                            end
                        end
                    end
                end
            end
            local _, updatedToEnd = GetPathfindNodesBlitz(v2)
            for _, n in next, updatedToEnd do
                local cframe = n.CFrame + Vector3.new(0, 3 + v2.Entity.HeightOffset, 0)
                EntityMoveTo(model, cframe, v2.Movement.Speed)
                task.spawn(entity.RunCallback, entity, "OnReachNode", n)
            end
        end

        -- Despawn
        if not model:GetAttribute("Despawning") then
            model:SetAttribute("Despawning", true)
            task.spawn(entity.RunCallback, entity, "OnDespawning")
            EntityMoveTo(model, model:GetPivot() - Vector3.new(0, 300, 0), v2.Movement.Speed)
            entity:Despawn()
        end
    end)
end

-- // Public: runJumpscare (old UI, kept as-is with modern guards) // --

local function loadSound(soundData)
    local sound = Instance.new("Sound")
    local soundId = tostring(soundData[1])
    local properties = soundData[2] or {}
    for i, v in next, properties do
        if i ~= "SoundId" and i ~= "Parent" then sound[i] = v end
    end
    if soundId:find("rbxasset://") then
        sound.SoundId = soundId
    else
        sound.SoundId = "rbxassetid://" .. soundId:gsub("%D", "")
    end
    sound.Parent = workspace
    return sound
end

Spawner.runJumpscare = function(config)
    local image1 = LoadCustomAsset(config.Image1)
    local image2 = LoadCustomAsset(config.Image2)
    local sound1, sound2 = nil, nil
    if config.Sound1 then sound1 = loadSound(config.Sound1) end
    if config.Sound2 then sound2 = loadSound(config.Sound2) end

    local JumpscareGui = Instance.new("ScreenGui")
    local Background   = Instance.new("Frame")
    local Face         = Instance.new("ImageLabel")

    JumpscareGui.Name = "JumpscareGui"
    JumpscareGui.IgnoreGuiInset = true
    JumpscareGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    Background.Name = "Background"
    Background.BackgroundColor3 = Color3.fromRGB(0,0,0)
    Background.BorderSizePixel = 0
    Background.Size = UDim2.new(1,0,1,0)
    Background.ZIndex = 999

    Face.Name = "Face"
    Face.AnchorPoint = Vector2.new(0.5,0.5)
    Face.BackgroundTransparency = 1
    Face.Position = UDim2.new(0.5,0,0.5,0)
    Face.ResampleMode = Enum.ResamplerMode.Pixelated
    Face.Size = UDim2.new(0,150,0,150)
    Face.Image = image1

    Face.Parent = Background
    Background.Parent = JumpscareGui
    JumpscareGui.Parent = CoreGui

    local teaseConfig = config.Tease or { false, Min = 1, Max = 3 }
    local absHeight = JumpscareGui.AbsoluteSize.Y
    local minTeaseSize = absHeight / 5
    local maxTeaseSize = absHeight / 2.5

    if teaseConfig[1] then
        local teaseAmount = math.random(teaseConfig.Min, teaseConfig.Max)
        if sound1 then sound1:Play() end
        for _ = teaseConfig.Min, teaseAmount do
            task.wait(math.random(100,200)/100)
            local growFactor = (maxTeaseSize - minTeaseSize) / teaseAmount
            Face.Size = UDim2.new(0, Face.AbsoluteSize.X + growFactor, 0, Face.AbsoluteSize.Y + growFactor)
        end
        task.wait(math.random(100,200)/100)
    end

    if config.Flashing and config.Flashing[1] then
        task.spawn(function()
            while JumpscareGui.Parent do
                Background.BackgroundColor3 = config.Flashing[2]
                task.wait(math.random(25,100)/1000)
                Background.BackgroundColor3 = Color3.new(0,0,0)
                task.wait(math.random(25,100)/1000)
            end
        end)
    end

    if config.Shake then
        task.spawn(function()
            local origin = Face.Position
            while JumpscareGui.Parent do
                Face.Position = origin + UDim2.new(0, math.random(-10,10), 0, math.random(-10,10))
                Face.Rotation = math.random(-5,5)
                task.wait()
            end
        end)
    end

    Face.Image = image2
    Face.Size = UDim2.new(0, maxTeaseSize, 0, maxTeaseSize)
    if sound2 then sound2:Play() end
    TweenService:Create(Face, TweenInfo.new(0.75),
        {Size = UDim2.new(0, absHeight*3, 0, absHeight*3), ImageTransparency = 0.5}):Play()
    task.wait(0.75)
    JumpscareGui:Destroy()
    if sound1 then sound1:Destroy() end
    if sound2 then sound2:Destroy() end
end

-- // Character / room bookkeeping // --

local function OnCharacterAdded(char)
    LastRespawn = tick()
    Character = char
    Humanoid  = char:WaitForChild("Humanoid")
    RootPart  = char.PrimaryPart or char:FindFirstChildWhichIsA("BasePart")
    Modules.Main_Game = require(PlayerGui:WaitForChild("MainUI").Initiator.Main_Game)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

for name, value in next, CONST.ATTR.PLAYER do
    LocalPlayer:SetAttribute(name, value)
end
LastRespawn = tick() - LocalPlayer:GetAttribute("SpawnProtection")

if not getgenv()._flatSpawnerSetup then
    getgenv()._flatSpawnerSetup = true
    local function GetAmbient(room)
        return room:GetAttribute("AmbientOriginal")
            or room:GetAttribute("Ambient")
            or Color3.fromRGB(67,51,56)
    end
    for _, room in next, CurrentRooms:GetChildren() do
        Storage.Ambient[room] = GetAmbient(room)
    end
    CurrentRooms.ChildAdded:Connect(function(room)
        Storage.Ambient[room] = GetAmbient(room)
    end)
    workspace.DescendantRemoving:Connect(function(instance)
        if instance.Name == "PathfindNodes" then
            local latest = GetCurrentRoom(true)
            if latest then
                instance:Clone().Parent = latest
            end
        end
    end)
end

getgenv().FlatSpawner = Spawner
return Spawner
