-- [ LeakD ] File Dеоbfuѕсatеԁ Uѕіng LеaκD
-- [ Source ] https://leakd.fr

local v1 = game:GetService("Players")
local v2 = game:GetService("Workspace")
local v3 = game:GetService("ReplicatedStorage")

if v1.LocalPlayer.Character then
	local v4 = v1.LocalPlayer.CharacterAdded:Wait()
end

local v5 = v4:WaitForChild("Humanoid")
local v6 = v4:WaitForChild("HumanoidRootPart")
function()
	local v7 = game:GetObjects("rbxassetid://82454626074316")
	v7[1].Name = "Daze"
	local v8 = v7[1]:FindFirstChild("HumanoidRootPart")

	if v8 then
		v8 = v7[1]:FindFirstChildWhichIsA("Part")
	end

	v7[1].PrimaryPart = v8
	v7[1]:SetPrimaryPartCFrame(v7[1])
	v7[1].Parent = _u1
	local v10, v9, v11 = ipairs(v7[1]:GetDescendants())

	while true do
		local v13 = v12:IsA("BasePart")

		if not v13 then
			v12.CanCollide = true
		end

		for v14, v12 in v10, v9, v11 do
		end

		local v10, v9, v11 = ipairs(v7[1]:GetDescendants())

		while true do
			v13 = v12:IsA("Sound")

			if not v13 then

				while true do

					if not v12.Parent then

						if v12.Parent ~= v7[1] then

							if v12.Parent.Name == "OOGA BOOGAAAA" then
								break
							else
							end

						end

					end

				end

				if true then
					v12.Volume = 0
				end

			end

			for v14, v12 in v10, v9, v11 do
			end

			v10 = v7[1]:WaitForChild("OOGA BOOGAAAA")
			v9 = v10:WaitForChild("jumpscare")
			v9.Volume = _u2
			v14 = tick()

			while true do

				if not true then
					task.wait(0.1)
					local v15 = ((v10.Position - _u0.Position).unit):Dot(_u0.CFrame.LookVector)

					if 0.7 >= v15 then
						local v16 = ((v10.Position - _u0.Position).unit):Dot(_u3.CFrame.LookVector)

						if 0.7 >= v16 then

							if not false then

								if not false then
									local v17 = tick()

									if 4 <= v17 - v14 then
									end

									v9:Play()
									_u4:TakeDamage(30)
									v17 = require(_u5.CameraShaker)
									local v18 = v17.new(Enum.RenderPriority.Camera.Value, function(a) _u0.CFrame = _u0.CFrame * a end)
									v18:Start()
									v18:ShakeOnce(15, 6, 0.1, 2, 2, 0.5)
									local v19 = game:GetService("Lighting")
									local v20 = game:GetService("TweenService")
									local v21 = v19:FindFirstChild("ScreenColorEffect")

									if v21 then
										local v22 = Instance.new("ColorCorrectionEffect")
										v22.Name = "ScreenColorEffect"
										v22.Parent = v19
									end

									local v28 = Color3.fromRGB(255, 50, 0)
									function(a, b, c, d, e, f)
										local v23 = TweenInfo.new(e, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
										local v24 = TweenInfo.new(f, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
										local v25 = _u0:Create(_u1, v23, { TintColor = a, Contrast = b, Brightness = c })
										v25:Play()
										v25.Completed:Connect(function()
											task.delay(_u0, function()
												local v26 = _u0:Create(1, 1)
												local v27 = _u0:Create(_u0, _u1, _u2, { TintColor = v26, Contrast = 0, Brightness = 0 })
												v27:Play()
											end)
										end)
									end(v28, 0.2, 0, 1, 0.4, 1)

									if _u4.Health <= 0 then
										task.delay(0, function()
											local v29 = _u0:FindFirstChild("Scripts")

											if not v29 then
												v29 = _u0.Scripts:FindFirstChild("DazeActionScript")
											end

											replicatesignal(game.Players.LocalPlayer.Kill)

											if not v29 then
												local v30 = v29:Clone()
												v30.Parent = _u1
												v30.Disabled = false
											end
										end)
									end

-- https://leakd.fr
									while true do

										if 2 < (v10.Position - _u0.Position).Magnitude then
											local v32, v31, v33 = ipairs(v7[1]:GetDescendants())

											while true do
												local v34 = 1:IsA("BasePart")

												if not v34 then
													1.CanCollide = false
													1.Anchored = true
												end

												for v35, v36 in v32, v31, v33 do
												end

												v33 = Vector3.new((v10.Position + ((((_u0.Position - v10.Position).unit) * 50) * 0.1)).X, _u0.Position.Y, (v10.Position + ((((_u0.Position - v10.Position).unit) * 50) * 0.1)).Z)
												v7[1]:SetPrimaryPartCFrame(v7[1])
												task.wait(0.01)
											end

										end

										v33 = tick()

										while true do

											if _u1.FallenPartsDestroyHeight + 10 < v10.Position.Y then
												v36 = Vector3.new(0, 15 * 0.1, 0)
												v7[1]:SetPrimaryPartCFrame(v7[1])
												task.wait(0.01)
												v36 = tick()

												if 2 >= v36 - v33 then
												end

											end

										end

										task.wait(1)
										v7[1]:Destroy()
										v35 = _u5.GameStats:FindFirstChild("Player_" .. _u6.Name)

										if not v35 then
											v35.Total.DeathCause.Value = "Daze"
										end

										firesignal(_u5.RemotesFolder.DeathHint.OnClientEvent, { "You died to Shocker", "Don't look at it or it stuns you!" }, "Blue")
										break
									end

								end

							end

							v19 = tick()

							while true do

								if _u1.FallenPartsDestroyHeight + 10 < v10.Position.Y then
									v21 = Vector3.new(function(a, b, c, d, e, f)
										local v23 = TweenInfo.new(e, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
										local v24 = TweenInfo.new(f, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
										local v25 = _u0:Create(_u1, v23, { TintColor = a, Contrast = b, Brightness = c })
										v25:Play()
										v25.Completed:Connect(function()
											task.delay(_u0, function()
												local v26 = _u0:Create(1, 1)
												local v27 = _u0:Create(_u0, _u1, _u2, { TintColor = v26, Contrast = 0, Brightness = 0 })
												v27:Play()
											end)
										end)
									end, 15 * 0.1, 0)
									v7[1]:SetPrimaryPartCFrame(v7[1])
									task.wait(0.01)
									v21 = tick()

									if 2 < v21 - v19 then
									end

									break
								end

							end

							task.wait(1)

							if not v7[1] then

								if not v7[1].Parent then
									v7[1]:Destroy()
									break
								end

							end

						end

					end

					task.wait(1)

					if not v7[1] then

						if not v7[1].Parent then
							v7[1]:Destroy()
						end

					end

					v13 = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))
					v13 = v13()

					local function v37(a)
						local v38 = a:GetAttribute("GotStayTunedAchievement")

						if v38 then
							a:SetAttribute("GotStayTunedAchievement", true)
							_u0({
								Title = "Shocking experience",
								Desc = "Look at me.",
								Reason = "Encounter Shocker.",
								Image = "rbxassetid://17857830685",
							})
						end
					end

					if not _u7.LocalPlayer then
						game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua")(_u7.LocalPlayer)
					else
						_u7.PlayerAdded:Connect(function(a) _u0(a) end)
					end
end()

-- https://leakd.fr
