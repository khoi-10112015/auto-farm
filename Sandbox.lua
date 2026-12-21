local P, TS, RS, REP, VIM, VU = game:GetService("Players"), game:GetService("TweenService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("VirtualInputManager"), game:GetService("VirtualUser")
local LP = P.LocalPlayer

getgenv().VisitedEliteServers = getgenv().VisitedEliteServers or {}
getgenv().VisitedEliteServers[game.JobId] = true

getgenv().SandboxHub = {
	TaskQueue = {},
	FarmLevel = false, FarmMastery = false, MasteryType = "Blox Fruit",
	KillAura = false, KillAuraRange = 180, FarmBoss = false,
	AutoYamaElite = getgenv().SBX_YamaElite or false, AutoPirateRaid = false,
	AutoRaid = false, SelectedChip = "Flame",
	AutoSaber = false, AutoBartilo = false, AutoCDK = false, AutoSoulGuitar = false,
	AutoKenV2 = false, AutoMirageGear = false, AutoVolcano = false, AutoKitsune = false,
	SeaEvent = false, AutoChest = false, AutoFruit = false, AutoBuyStock = false,
	AutoStats = false, StatTarget = "Melee",
	EnemyHitbox = false, SelfShrink = false,
	BringMobs = true, BringRadius = 320, WalkWater = true, AutoHaki = true,
	AutoV3V4 = false, FastAttack = true, AttackSpeed = 300, FlySpeed = 340,
	HoverHeight = 14, Weapon = "Melee",
	ESP_Fruits = false, ESP_Chests = false, ESP_Players = false, AntiAFK = true,
	IsHopping = false, NoclipConn = nil, Tween = nil
}
local SH = getgenv().SandboxHub
if SH.AutoYamaElite then table.insert(SH.TaskQueue, "AutoYamaElite") end

SH.SetTask = function(key, state)
	SH[key] = state
	for i = #SH.TaskQueue, 1, -1 do if SH.TaskQueue[i] == key then table.remove(SH.TaskQueue, i) end end
	if state then table.insert(SH.TaskQueue, key) end
end

SH.GetActiveTask = function()
	while #SH.TaskQueue > 0 do
		local first = SH.TaskQueue[1]
		if SH[first] then return first else table.remove(SH.TaskQueue, 1) end
	end
	return nil
end

SH.ResetDefaultSettings = function()
	SH.AttackSpeed = 300; SH.FlySpeed = 340; SH.HoverHeight = 14; SH.BringRadius = 320
	SH.BringMobs = true; SH.WalkWater = true; SH.AutoHaki = true; SH.FastAttack = true
	SH.AntiAFK = true; SH.Weapon = "Melee"; SH.EnemyHitbox = false; SH.SelfShrink = false
end

LP.Idled:Connect(function() if SH.AntiAFK then pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end) end end)

-- Hệ thống Custom Hitbox (Đối thủ 10x10x5 | Bản thân 0.1x0.1x0.2)
local ENEMY_HB, SELF_HB, DEF_HB = Vector3.new(10, 10, 5), Vector3.new(0.1, 0.1, 0.2), Vector3.new(2, 2, 1)
local function applyHB(m, sz, vis)
	if not m then return end
	local r, h = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
	if not r or not h then return end
	if sz and h.Health > 0 then
		r.Size = sz; r.CanCollide = false
		if vis then r.Transparency = 0.75; r.Color = Color3.fromRGB(0, 215, 255); r.Material = Enum.Material.Neon else r.Transparency = 1 end
	elseif r.Size ~= DEF_HB then
		r.Size = DEF_HB; r.Transparency = 1; r.CanCollide = false
	end
end

RS.Heartbeat:Connect(function()
	if LP.Character then applyHB(LP.Character, SH.SelfShrink and SELF_HB or nil, false) end
	for _, plr in ipairs(P:GetPlayers()) do
		if plr ~= LP and plr.Character then applyHB(plr.Character, SH.EnemyHitbox and ENEMY_HB or nil, true) end
	end
	local en = workspace:FindFirstChild("Enemies")
	if en then for _, mob in ipairs(en:GetChildren()) do applyHB(mob, SH.EnemyHitbox and ENEMY_HB or nil, true) end end
end)
local P, TS, RS, REP, VIM = game:GetService("Players"), game:GetService("TweenService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("VirtualInputManager")
local LP = P.LocalPlayer
local SH = getgenv().SandboxHub
if not SH then warn("Hãy chạy Khung 1 trước!") return end

SH.CommF = function() local r = REP:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommF_") end

local waterPart = Instance.new("Part", workspace)
waterPart.Name = "SandboxWaterPlatform"; waterPart.Size = Vector3.new(250, 2, 250); waterPart.Anchored = true; waterPart.Transparency = 1
RS.Heartbeat:Connect(function()
	waterPart.CanCollide = SH.WalkWater
	local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if r and SH.WalkWater then waterPart.CFrame = CFrame.new(r.Position.X, -1.2, r.Position.Z) end
end)

SH.SetNoclip = function(state)
	if state then
		if SH.NoclipConn then return end
		SH.NoclipConn = RS.Stepped:Connect(function()
			local c = LP.Character
			if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
		end)
	else if SH.NoclipConn then SH.NoclipConn:Disconnect(); SH.NoclipConn = nil end end
end

SH.Fly = function(cf)
	local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not r then return end
	local bv = r:FindFirstChild("SHFlyBV") or Instance.new("BodyVelocity", r)
	bv.Name = "SHFlyBV"; bv.MaxForce = Vector3.new(1e6, 1e6, 1e6); bv.Velocity = Vector3.zero
	local d = (cf.Position - r.Position).Magnitude
	if d <= 10 then if SH.Tween then SH.Tween:Cancel(); SH.Tween = nil end r.CFrame = cf; return end
	if SH.Tween then SH.Tween:Cancel() end
	SH.Tween = TS:Create(r, TweenInfo.new(d / SH.FlySpeed, Enum.EasingStyle.Linear), { CFrame = cf }); SH.Tween:Play()
end

SH.StopFly = function()
	if SH.Tween then SH.Tween:Cancel(); SH.Tween = nil end
	local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if r and r:FindFirstChild("SHFlyBV") then r.SHFlyBV:Destroy() end
end

SH.EquipToolType = function(tType)
	local c = LP.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); if not c or not h then return end
	local ct = c:FindFirstChildOfClass("Tool")
	if not ct or ct.ToolTip ~= tType then
		for _, t in ipairs(LP.Backpack:GetChildren()) do if t:IsA("Tool") and t.ToolTip == tType then h:EquipTool(t); break end end
	end
end

SH.EquipAndBuff = function(overrideWep)
	local c = LP.Character; if not c then return end
	if SH.AutoHaki and not c:FindFirstChild("HasBuso") then pcall(function() SH.CommF():InvokeServer("Buso") end) end
	if SH.AutoV3V4 then
		pcall(function()
			local ce = REP:FindFirstChild("Remotes") and REP.Remotes:FindFirstChild("CommE")
			if ce then ce:FireServer("ActivateAbility") end
			VIM:SendKeyEvent(true, Enum.KeyCode.Y, false, game); VIM:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
		end)
	end
	if SH.AutoStats then
		pcall(function() local pts = LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Points"); if pts and pts.Value > 0 then SH.CommF():InvokeServer("AddPoint", SH.StatTarget, 3) end end)
	end
	SH.EquipToolType(overrideWep or SH.Weapon)
end

SH.Attack = function(mobName, centerPos, overrideWep, rangeLimit)
	SH.EquipAndBuff(overrideWep)
	if not SH.FastAttack and not SH.KillAura then return end
	local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local hits, prim = {}, nil
	for _, folder in ipairs({ workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("SeaBeasts") }) do
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if mh and mr and mh.Health > 0 and (not mobName or m.Name:find(mobName, 1, true)) then
					if not rangeLimit or (r and (mr.Position - r.Position).Magnitude <= rangeLimit) then
						if SH.BringMobs and centerPos and (mr.Position - centerPos).Magnitude < SH.BringRadius then
							mr.CFrame = CFrame.new(centerPos); mr.CanCollide = false; mh.WalkSpeed = 0
						end
						if not prim then prim = mr end; table.insert(hits, { m, mr })
					end
				end
			end
		end
	end
	if prim and #hits > 0 then
		pcall(function()
			local Net = REP.Modules.Net
			local burst = SH.KillAura and 8 or math.max(1, math.floor(SH.AttackSpeed / 125))
			for _ = 1, burst do Net["RE/RegisterAttack"]:FireServer(0); Net["RE/RegisterHit"]:FireServer(prim, hits) end
		end)
	end
end
local P, REP, TP, HS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("TeleportService"), game:GetService("HttpService")
local LP = P.LocalPlayer
local SH = getgenv().SandboxHub
if not SH then warn("Hãy chạy Khung 1 trước!") return end

SH.GetQuestByLevel = function()
	local l = LP:FindFirstChild("Data") and LP.Data.Level.Value or 1
	local pid = game.PlaceId
	if pid == 2753915549 then
		if l < 15 then return "Bandit", "BanditQuest1", 1, Vector3.new(1060, 16, 1547)
		elseif l < 30 then return "Monkey", "JungleQuest", 1, Vector3.new(-1601, 36, 153)
		elseif l < 60 then return "Gorilla", "JungleQuest", 2, Vector3.new(-1601, 36, 153)
		elseif l < 90 then return "Pirate", "BuggyQuest1", 1, Vector3.new(-1140, 4, 3828)
		elseif l < 120 then return "Brute", "BuggyQuest1", 2, Vector3.new(-1140, 4, 3828)
		elseif l < 150 then return "Desert Bandit", "DesertQuest", 1, Vector3.new(897, 6, 4388)
		elseif l < 210 then return "Snow Bandit", "SnowQuest", 1, Vector3.new(1386, 87, -1298)
		elseif l < 300 then return "Chief Petty Officer", "MarineQuest2", 1, Vector3.new(-5035, 28, 4324)
		elseif l < 450 then return "Sky Bandit", "SkyQuest", 1, Vector3.new(-4841, 717, -2623)
		elseif l < 625 then return "Royal Squad", "SkyExp2Quest", 1, Vector3.new(-7903, 5635, -1411)
		else return "Galley Pirate", "FountainQuest", 1, Vector3.new(5258, 38, 4050) end
	elseif pid == 4442272183 then
		if l < 775 then return "Raider", "Area1Quest", 1, Vector3.new(-427, 73, 1835)
		elseif l < 875 then return "Mercenary", "Area1Quest", 2, Vector3.new(-427, 73, 1835)
		elseif l < 950 then return "Swan Pirate", "Area2Quest", 1, Vector3.new(635, 73, 918)
		elseif l < 1100 then return "Marine Lieutenant", "MarineQuest3", 1, Vector3.new(-2441, 73, -3219)
		elseif l < 1250 then return "Snow Trooper", "SnowMountainQuest", 1, Vector3.new(607, 401, -5371)
		elseif l < 1400 then return "Lab Subordinate", "IceSideQuest", 1, Vector3.new(-6061, 15, -4904)
		else return "Sea Soldier", "ForgottenQuest", 1, Vector3.new(-3056, 236, -10148) end
	else
		if l < 1575 then return "Pirate Millionaire", "PiratePortQuest", 1, Vector3.new(-289, 43, 5580)
		elseif l < 1700 then return "Dragon Crew Warrior", "AmazonQuest", 1, Vector3.new(5833, 51, -1103)
		elseif l < 1850 then return "Marine Commodore", "MarineTreeIsland", 1, Vector3.new(2180, 28, -6737)
		elseif l < 2000 then return "Forest Pirate", "DeepForestIsland1", 1, Vector3.new(-13232, 332, -7626)
		elseif l < 2200 then return "Reborn Skeleton", "HauntedQuest1", 1, Vector3.new(-9480, 142, 5566)
		elseif l < 2450 then return "Cookie Crafter", "CakeQuest1", 1, Vector3.new(-2022, 36, -12030)
		else return "Isle Outlaw", "TikiQuest1", 1, Vector3.new(-16548, 55, -173) end
	end
end

SH.HopEliteServer = function()
	if SH.IsHopping then return end
	SH.IsHopping = true
	local qot = queue_on_teleport or (syn and syn.queue_on_teleport)
	if qot then pcall(function() qot([[getgenv().SBX_YamaElite = true]]) end) end

	local list = {}
	local url = string.format("https://roblox.com", tostring(game.PlaceId))
	local ok, raw = pcall(function() return game:HttpGet(url) end)
	if ok and raw then
		local data = HS:JSONDecode(raw)
		if data and data.data then
			for _, srv in ipairs(data.data) do
				if srv.id and srv.id ~= game.JobId and not getgenv().VisitedEliteServers[srv.id] then
					if srv.playing and srv.maxPlayers and srv.playing < (srv.maxPlayers - 2) and srv.playing >= 2 then table.insert(list, srv.id) end
				end
			end
		end
	end
	if #list == 0 then table.clear(getgenv().VisitedEliteServers); getgenv().VisitedEliteServers[game.JobId] = true; SH.IsHopping = false; return end
	for _ = 1, math.min(5, #list) do
		if not SH.AutoYamaElite then break end
		local jobId = table.remove(list, math.random(1, #list))
		getgenv().VisitedEliteServers[jobId] = true
		pcall(function() TP:TeleportToPlaceInstance(game.PlaceId, jobId, LP) end)
		task.wait(3.5)
	end
	SH.IsHopping = false
end

local function attachESP(part, tag, txt, col)
	if not part or not part.Parent then return end
	local bg = part:FindFirstChild(tag)
	if not bg then
		bg = Instance.new("BillboardGui", part); bg.Name = tag; bg.AlwaysOnTop = true; bg.Size = UDim2.new(0, 160, 0, 30); bg.StudsOffset = Vector3.new(0, 2.5, 0)
		local l = Instance.new("TextLabel", bg); l.Name = "Lbl"; l.Size = UDim2.new(1, 0, 1, 0); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBold; l.TextSize = 11; l.TextStrokeTransparency = 0.3
	end
	local l = bg:FindFirstChild("Lbl"); if l then l.Text = txt; l.TextColor3 = col end
end

local function clearESP(tag)
	for _, o in ipairs(workspace:GetDescendants()) do if o.Name == tag and o:IsA("BillboardGui") then o:Destroy() end end
end

task.spawn(function()
	local stockTargets = { "Dragon-Dragon", "Kitsune-Kitsune", "Leopard-Leopard", "Dough-Dough", "Buddha-Buddha", "Portal-Portal" }
	while task.wait(0.7) do
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if SH.ESP_Fruits and r then
			for _, o in ipairs(workspace:GetChildren()) do
				if (o:IsA("Tool") or o:IsA("Model")) and (o.Name:lower():find("fruit") or o:FindFirstChild("Handle")) then
					local hd = o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart")
					if hd then attachESP(hd, "SBX_FESP", string.format("[TRÁI] %s (%dm)", o.Name, math.floor((hd.Position - r.Position).Magnitude)), Color3.fromRGB(255, 85, 85)) end
				end
			end
		else clearESP("SBX_FESP") end

		if SH.ESP_Chests and r then
			for _, o in ipairs(workspace:GetDescendants()) do
				if o:IsA("BasePart") and o.Name:find("Chest") and o.Transparency < 1 and o:FindFirstChildOfClass("TouchTransmitter") then
					attachESP(o, "SBX_CESP", string.format("[RƯƠNG] (%dm)", math.floor((o.Position - r.Position).Magnitude)), Color3.fromRGB(255, 215, 65))
				end
			end
		else clearESP("SBX_CESP") end

		if SH.ESP_Players and r then
			for _, plr in ipairs(P:GetPlayers()) do
				if plr ~= LP and plr.Character then
					local pr, ph = plr.Character:FindFirstChild("HumanoidRootPart"), plr.Character:FindFirstChildOfClass("Humanoid")
					if pr and ph and ph.Health > 0 then
						attachESP(pr, "SBX_PESP", string.format("%s [%d HP] (%dm)", plr.Name, math.floor(ph.Health), math.floor((pr.Position - r.Position).Magnitude)), Color3.fromRGB(85, 225, 255))
					end
				end
			end
		else clearESP("SBX_PESP") end

		if SH.AutoBuyStock then pcall(function() local comm = SH.CommF(); if comm then for _, code in ipairs(stockTargets) do comm:InvokeServer("BuyFruit", code) end end end) end
	end
end)
local P = game:GetService("Players")
local LP = P.LocalPlayer
local SH = getgenv().SandboxHub
if not SH then warn("Hãy chạy Khung 1 đến 3 trước!") return end

SH.RunPart1Tasks = function(activeTask, c, r)
	if activeTask == "AutoVolcano" then
		local map = workspace:FindFirstChild("Map"); local pre = map and map:FindFirstChild("PrehistoricIsland")
		if pre then
			for _, o in ipairs(pre:GetDescendants()) do
				if o.Name:find("DragonEgg") or o.Name:find("Egg") then
					local p = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart")
					if p then SH.Fly(p.CFrame); pcall(function() local pr = o:FindFirstChildWhichIsA("ProximityPrompt", true); if pr then fireproximityprompt(pr) end end) end
				end
			end
			for _, o in ipairs(pre:GetDescendants()) do
				if o:IsA("ProximityPrompt") and o.Enabled then
					local p = o.Parent:IsA("BasePart") and o.Parent or o.Parent:FindFirstChildWhichIsA("BasePart")
					if p then SH.Fly(p.CFrame); pcall(function() fireproximityprompt(o) end) end
				end
			end
			for _, m in ipairs(workspace.Enemies:GetChildren()) do
				local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
				if mh and mr and mh.Health > 0 and (mr.Position - r.Position).Magnitude < 1200 then
					SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0))); SH.Attack(m.Name, mr.Position); break
				end
			end
		end
		return true

	elseif activeTask == "AutoKitsune" then
		local map = workspace:FindFirstChild("Map")
		if map and map:FindFirstChild("KitsuneIsland") then
			for _, o in ipairs(workspace:GetDescendants()) do
				if o.Name:find("Ember") or o.Name:find("Azure") then
					local p = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart")
					if p then SH.Fly(p.CFrame); break end
				end
			end
		end
		return true

	elseif activeTask == "AutoMirageGear" then
		local map = workspace:FindFirstChild("Map"); local mirage = map and map:FindFirstChild("MysticIsland")
		if mirage then
			local gear = nil
			for _, d in ipairs(mirage:GetDescendants()) do
				if d:IsA("BasePart") and (d.Name:find("Gear") or (d.Material == Enum.Material.Neon and d.Color.B > 0.7)) then gear = d; break end
			end
			if gear then
				SH.Fly(gear.CFrame); pcall(function() firetouchinterest(r, gear, 0); firetouchinterest(r, gear, 1) end)
			else
				local top, maxY = nil, -9999
				for _, p in ipairs(mirage:GetDescendants()) do if p:IsA("BasePart") and p.Position.Y > maxY then maxY = p.Position.Y; top = p end end
				if top then
					SH.Fly(top.CFrame + Vector3.new(0, 6, 0))
					local moonDir = game:GetService("Lighting"):GetMoonDirection()
					workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, workspace.CurrentCamera.CFrame.Position + moonDir * 100)
					pcall(function() game:GetService("ReplicatedStorage").Remotes.CommE:FireServer("ActivateAbility") end)
				end
			end
		end
		return true

	elseif activeTask == "AutoSaber" then
		if LP.Backpack:FindFirstChild("Saber") or c:FindFirstChild("Saber") then SH.SetTask("AutoSaber", false); return true end
		local jungle = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Jungle")
		if jungle then
			for _, p in ipairs(jungle:GetDescendants()) do
				if p:IsA("BasePart") and p.Name:find("Button") and p.BrickColor ~= BrickColor.new("Bright green") then
					SH.Fly(p.CFrame); pcall(function() firetouchinterest(r, p, 0); firetouchinterest(r, p, 1) end); task.wait(0.2)
				end
			end
		end
		local sb = nil
		for _, m in ipairs(workspace.Enemies:GetChildren()) do
			if m.Name:find("Saber Expert") and m:FindFirstChildOfClass("Humanoid") and m.Humanoid.Health > 0 then sb = m; break end
		end
		if sb then
			local mr = sb:FindFirstChild("HumanoidRootPart")
			SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0))); SH.Attack("Saber Expert", mr.Position)
		else SH.Fly(CFrame.new(-1402, 30, 8)) end
		return true

	elseif activeTask == "AutoBartilo" then
		pcall(function() SH.CommF():InvokeServer("BartiloQuestProgress", "Bartilo") end)
		local jeremy = nil
		for _, m in ipairs(workspace.Enemies:GetChildren()) do
			if m.Name:find("Jeremy") and m:FindFirstChildOfClass("Humanoid") and m.Humanoid.Health > 0 then jeremy = m; break end
		end
		if jeremy then
			local mr = jeremy:FindFirstChild("HumanoidRootPart")
			SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0))); SH.Attack("Jeremy", mr.Position)
		else
			local qUI = LP.PlayerGui:FindFirstChild("Main") and LP.PlayerGui.Main:FindFirstChild("Quest")
			if qUI and not qUI.Visible then
				SH.Fly(CFrame.new(635, 73, 918))
				if (r.Position - Vector3.new(635, 73, 918)).Magnitude < 15 then pcall(function() SH.CommF():InvokeServer("StartQuest", "Area2Quest", 1) end) end
			else
				for _, m in ipairs(workspace.Enemies:GetChildren()) do
					local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
					if m.Name == "Swan Pirate" and mh and mr and mh.Health > 0 then
						SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0))); SH.Attack("Swan Pirate", mr.Position); break
					end
				end
			end
		end
		return true
	end
	return false
end
local P, REP = game:GetService("Players"), game:GetService("ReplicatedStorage")
local LP = P.LocalPlayer
local SH = getgenv().SandboxHub
if not SH then warn("Hãy chạy Khung 1 đến 4 trước!") return end

local eliteNames = { "Diablo", "Deandre", "Urban" }
local kenFruits = {
	{ name = "Banana", pos = Vector3.new(2681, 1682, -7190) },
	{ name = "Apple", pos = Vector3.new(-13274, 532, -7579) },
	{ name = "Pineapple", pos = Vector3.new(-290, 44, 5368) }
}
local noEliteTicks = 0

SH.RunPart2Tasks = function(activeTask, c, r)
	if activeTask == "AutoYamaElite" then
		if LP.Backpack:FindFirstChild("Yama") or c:FindFirstChild("Yama") then SH.SetTask("AutoYamaElite", false); getgenv().SBX_YamaElite = false; return true end
		local foundElite = nil
		for _, folder in ipairs({ workspace:FindFirstChild("Enemies"), REP }) do
			if folder then
				for _, m in ipairs(folder:GetChildren()) do
					for _, en in ipairs(eliteNames) do
						if m.Name:find(en, 1, true) then
							local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
							if mh and mr and mh.Health > 0 then foundElite = m; break end
						end
					end
					if foundElite then break end
				end
			end
			if foundElite then break end
		end
		if foundElite then
			noEliteTicks = 0
			local qUI = LP.PlayerGui:FindFirstChild("Main") and LP.PlayerGui.Main:FindFirstChild("Quest")
			if qUI and not qUI.Visible then pcall(function() SH.CommF():InvokeServer("EliteHunter") end) end
			local mr = foundElite:FindFirstChild("HumanoidRootPart")
			SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0)) * CFrame.Angles(math.rad(-90), 0, 0))
			SH.Attack(foundElite.Name, mr.Position)
		else
			SH.StopFly(); noEliteTicks += 1
			if noEliteTicks >= 25 and not SH.IsHopping then noEliteTicks = 0; SH.HopEliteServer() end
		end
		return true

	elseif activeTask == "AutoKenV2" then
		local hasAll = true
		for _, fInfo in ipairs(kenFruits) do
			if not LP.Backpack:FindFirstChild(fInfo.name) and not c:FindFirstChild(fInfo.name) then
				hasAll = false; SH.Fly(CFrame.new(fInfo.pos))
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj.Name == fInfo.name and obj:IsA("Tool") and obj:FindFirstChild("Handle") then SH.Fly(obj.Handle.CFrame); break end
				end
				break
			end
		end
		if hasAll then
			SH.Fly(CFrame.new(-12550, 337, -7480))
			pcall(function() SH.CommF():InvokeServer("CitizenQuestProgress", "Citizen"); SH.CommF():InvokeServer("KenTalk2", "Start"); SH.CommF():InvokeServer("KenTalk2", "Buy") end)
		end
		return true

	elseif activeTask == "AutoSoulGuitar" then
		if LP.Backpack:FindFirstChild("Soul Guitar") or c:FindFirstChild("Soul Guitar") then SH.SetTask("AutoSoulGuitar", false); return true end
		pcall(function() SH.CommF():InvokeServer("gravestoneEvent", 2); SH.CommF():InvokeServer("soulGuitarBuy", true) end)
		for _, m in ipairs(workspace.Enemies:GetChildren()) do
			local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
			if mh and mr and mh.Health > 0 and (m.Name:find("Zombie") or m.Name:find("Reborn")) then
				SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0))); SH.Attack(m.Name, mr.Position); break
			end
		end
		return true

	elseif activeTask == "AutoCDK" then
		if LP.Backpack:FindFirstChild("Cursed Dual Katana") or c:FindFirstChild("Cursed Dual Katana") then SH.SetTask("AutoCDK", false); return true end
		pcall(function() SH.CommF():InvokeServer("CDKQuest", "Progress", "Good"); SH.CommF():InvokeServer("CDKQuest", "Progress", "Evil") end)
		for _, m in ipairs(workspace.Enemies:GetChildren()) do
			local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
			if mh and mr and mh.Health > 0 and (m.Name:find("Elite") or m.Name:find("Ghost") or m.Name:find("Skeleton")) then
				SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0))); SH.Attack(m.Name, mr.Position); break
			end
		end
		return true
	end
	return false
end
local P, VIM = game:GetService("Players"), game:GetService("VirtualInputManager")
local LP = P.LocalPlayer
local SH = getgenv().SandboxHub
if not SH then warn("Hãy chạy Khung 1 đến 5 trước!") return end

task.spawn(function()
	local castlePos = Vector3.new(-5075, 314, -3150)

	while task.wait(0.05) do
		local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local h = c and c:FindFirstChildOfClass("Humanoid")
		if not c or not r or not h or h.Health <= 0 then continue end

		if SH.KillAura then SH.Attack(nil, nil, nil, SH.KillAuraRange) end

		if SH.AutoFruit then
			for _, obj in ipairs(workspace:GetChildren()) do
				if (obj:IsA("Tool") or obj:IsA("Model")) and (obj.Name:lower():find("fruit") or obj:FindFirstChild("Handle")) then
					local hd = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
					if hd then SH.Fly(hd.CFrame); break end
				end
			end
			for _, box in ipairs({ LP.Backpack, c }) do
				for _, it in ipairs(box:GetChildren()) do
					if it:IsA("Tool") and it.Name:lower():find("fruit") then
						local clean = it.Name:gsub(" Fruit", ""):gsub("%s+", "")
						pcall(function() SH.CommF():InvokeServer("StoreFruit", clean .. "-" .. clean, it) end)
					end
				end
			end
		end

		if SH.AutoChest then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BasePart") and obj.Name:find("Chest") and obj.Transparency < 1 and obj:FindFirstChildOfClass("TouchTransmitter") then
					r.CFrame = obj.CFrame; pcall(function() firetouchinterest(r, obj, 0); firetouchinterest(r, obj, 1) end); task.wait(0.12); break
				end
			end
		end

		local activeTask = SH.GetActiveTask()
		if not activeTask then if not SH.AutoFruit then SH.StopFly(); SH.SetNoclip(false) end; continue end

		SH.SetNoclip(true)
		if SH.RunPart1Tasks and SH.RunPart1Tasks(activeTask, c, r) then continue end
		if SH.RunPart2Tasks and SH.RunPart2Tasks(activeTask, c, r) then continue end

		if activeTask == "AutoPirateRaid" then
			local found = false
			for _, m in ipairs(workspace.Enemies:GetChildren()) do
				local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
				if mh and mr and mh.Health > 0 and (mr.Position - castlePos).Magnitude < 1200 then
					found = true; SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0))); SH.Attack(m.Name, mr.Position); break
				end
			end
			if not found then SH.Fly(CFrame.new(castlePos + Vector3.new(0, 20, 0))) end

		elseif activeTask == "AutoRaid" then
			local foundRaid = false
			for _, m in ipairs(workspace.Enemies:GetChildren()) do
				local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
				if mh and mr and mh.Health > 0 and (mr.Position - r.Position).Magnitude < 1800 then
					foundRaid = true; SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight + 2, 0))); SH.Attack(m.Name, mr.Position); break
				end
			end
			if not foundRaid then
				pcall(function() SH.CommF():InvokeServer("RaidsNpc", "Select", SH.SelectedChip); SH.CommF():InvokeServer("Awakener", "Check"); SH.CommF():InvokeServer("Awakener", "Awaken") end)
				local loc = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
				if loc then
					for _, isl in ipairs(loc:GetChildren()) do
						if isl.Name:find("Island") and isl.Position.Y > 2000 and (isl.Position - r.Position).Magnitude > 150 then SH.Fly(isl.CFrame + Vector3.new(0, 40, 0)); break end
					end
				end
			end

		elseif activeTask == "FarmMastery" or activeTask == "FarmLevel" then
			local mn, qn, ql, np = SH.GetQuestByLevel()
			local qUI = LP.PlayerGui:FindFirstChild("Main") and LP.PlayerGui.Main:FindFirstChild("Quest")
			if qUI and not qUI.Visible then
				SH.Fly(CFrame.new(np))
				if (r.Position - np).Magnitude < 15 then pcall(function() SH.CommF():InvokeServer("StartQuest", qn, ql) end) end
			else
				for _, m in ipairs(workspace.Enemies:GetChildren()) do
					local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
					if m.Name == mn and mh and mr and mh.Health > 0 then
						SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight, 0), mr.Position))
						if activeTask == "FarmMastery" and (mh.Health / mh.MaxHealth) * 100 <= 25 then
							SH.EquipToolType(SH.MasteryType)
							for _, k in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C }) do VIM:SendKeyEvent(true, k, false, game); VIM:SendKeyEvent(false, k, false, game) end
						else
							SH.Attack(mn, mr.Position, activeTask == "FarmMastery" and "Melee" or nil)
						end
						break
					end
				end
			end

		elseif activeTask == "FarmBoss" or activeTask == "SeaEvent" then
			for _, folder in ipairs({ workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("SeaBeasts") }) do
				if folder then
					for _, m in ipairs(folder:GetChildren()) do
						local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
						if mh and mr and mh.Health > 0 then
							local isBoss = (activeTask == "FarmBoss") and (mh.MaxHealth >= 18000 or m.Name:find("Boss"))
							local isSea = (activeTask == "SeaEvent") and (mr.Position - r.Position).Magnitude < 2500
							if isBoss or isSea then SH.Fly(CFrame.new(mr.Position + Vector3.new(0, SH.HoverHeight + 2, 0))); SH.Attack(); break end
						end
					end
				end
			end
		end
	end
end)
local LP = game:GetService("Players").LocalPlayer
local SH = getgenv().SandboxHub
if not SH then warn("Hãy chạy Khung 1 đến 6 trước!") return end

local pg = LP:WaitForChild("PlayerGui")
if pg:FindFirstChild("SandboxHubGui") then pg.SandboxHubGui:Destroy() end

local gui = Instance.new("ScreenGui", pg); gui.Name = "SandboxHubGui"; gui.ResetOnSpawn = false

local mini = Instance.new("TextButton", gui)
mini.Size = UDim2.new(0, 44, 0, 44); mini.Position = UDim2.new(0.02, 0, 0.18, 0)
mini.BackgroundColor3 = Color3.fromRGB(20, 24, 34); mini.Text = "SBX"; mini.TextColor3 = Color3.fromRGB(0, 225, 255)
mini.Font = Enum.Font.GothamBlack; mini.TextSize = 13; mini.Active = true; mini.Draggable = true
Instance.new("UICorner", mini).CornerRadius = UDim.new(1, 0)
local ms = Instance.new("UIStroke", mini); ms.Color = Color3.fromRGB(0, 225, 255); ms.Thickness = 2

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 470, 0, 330); main.Position = UDim2.new(0.5, -235, 0.5, -165)
main.BackgroundColor3 = Color3.fromRGB(16, 18, 25); main.Active = true; main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local fs = Instance.new("UIStroke", main); fs.Color = Color3.fromRGB(0, 210, 255); fs.Thickness = 1.5

mini.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

local header = Instance.new("TextLabel", main)
header.Size = UDim2.new(1, 0, 0, 28); header.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
header.Text = "  SANDBOX HUB // HÀNG ĐỢI THEO THỨ TỰ & HITBOX"
header.TextColor3 = Color3.fromRGB(0, 225, 255); header.Font = Enum.Font.GothamBold; header.TextSize = 11; header.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local queueBar = Instance.new("TextLabel", main)
queueBar.Size = UDim2.new(0.96, 0, 0, 22); queueBar.Position = UDim2.new(0.02, 0, 0, 31)
queueBar.BackgroundColor3 = Color3.fromRGB(28, 34, 48); queueBar.Text = "  Thứ tự thực hiện: Trống"
queueBar.TextColor3 = Color3.fromRGB(255, 215, 75); queueBar.Font = Enum.Font.GothamSemibold; queueBar.TextSize = 10; queueBar.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", queueBar).CornerRadius = UDim.new(0, 5)

local tabBar = Instance.new("Frame", main)
tabBar.Size = UDim2.new(0, 118, 0, 264); tabBar.Position = UDim2.new(0, 6, 0, 58); tabBar.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)

local area = Instance.new("Frame", main)
area.Size = UDim2.new(0, 332, 0, 264); area.Position = UDim2.new(0, 130, 0, 58); area.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
Instance.new("UICorner", area).CornerRadius = UDim.new(0, 8)

SH.UI = { Pages = {}, TabBtns = {}, Refreshes = {}, QueueBar = queueBar, TabBar = tabBar }

SH.MakePage = function(name)
	local p = Instance.new("ScrollingFrame", area)
	p.Size = UDim2.new(0.94, 0, 0.94, 0); p.Position = UDim2.new(0.03, 0, 0.03, 0)
	p.BackgroundTransparency = 1; p.ScrollBarThickness = 4; p.Visible = false; p.CanvasSize = UDim2.new(0, 0, 0, 680)
	Instance.new("UIListLayout", p).Padding = UDim.new(0, 5)
	SH.UI.Pages[name] = p; return p
end

SH.AddQueueToggle = function(p, txt, key, onChange)
	local b = Instance.new("TextButton", p)
	b.Size = UDim2.new(0.98, 0, 0, 30); b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.TextColor3 = Color3.new(1, 1, 1)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	local function u()
		local idx = table.find(SH.TaskQueue, key)
		b.Text = (idx and ("[" .. idx .. "] ") or "") .. txt .. ": " .. (SH[key] and "BẬT" or "TẮT")
		b.BackgroundColor3 = SH[key] and Color3.fromRGB(35, 165, 80) or Color3.fromRGB(45, 50, 65)
	end
	table.insert(SH.UI.Refreshes, u); u()
	b.MouseButton1Click:Connect(function()
		local nextState = not SH[key]; SH.SetTask(key, nextState)
		if onChange then onChange(nextState) end
		for _, fn in ipairs(SH.UI.Refreshes) do fn() end
	end)
end

SH.AddSettingToggle = function(p, txt, key)
	local b = Instance.new("TextButton", p)
	b.Size = UDim2.new(0.98, 0, 0, 30); b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.TextColor3 = Color3.new(1, 1, 1)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	local function u()
		b.Text = txt .. ": " .. (SH[key] and "BẬT" or "TẮT")
		b.BackgroundColor3 = SH[key] and Color3.fromRGB(35, 165, 80) or Color3.fromRGB(45, 50, 65)
	end
	table.insert(SH.UI.Refreshes, u); u()
	b.MouseButton1Click:Connect(function() SH[key] = not SH[key]; u() end)
end

SH.AddAction = function(p, txt, col, fn)
	local b = Instance.new("TextButton", p)
	b.Size = UDim2.new(0.98, 0, 0, 30); b.BackgroundColor3 = col; b.Text = txt; b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.TextColor3 = Color3.new(1, 1, 1)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6); b.MouseButton1Click:Connect(fn); return b
end

local p1 = SH.MakePage("Farm & Aura")
local p2 = SH.MakePage("Volcano/Dragon")
local p3 = SH.MakePage("Nhiệm Vụ Ẩn")

SH.AddQueueToggle(p1, "Auto Farm Level (Sea 1-2-3)", "FarmLevel")
SH.AddQueueToggle(p1, "Auto Farm Mastery (Kết Liễu)", "FarmMastery")
local masB = SH.AddAction(p1, "Luyện Mastery: Blox Fruit", Color3.fromRGB(135, 65, 185), function() end)
masB.MouseButton1Click:Connect(function() SH.MasteryType = (SH.MasteryType == "Blox Fruit") and "Gun" or "Blox Fruit"; masB.Text = "Luyện Mastery: " .. SH.MasteryType end)
SH.AddQueueToggle(p1, "Auto Đánh Hải Tặc (Pirate Raid)", "AutoPirateRaid")
SH.AddSettingToggle(p1, "Kill Aura (Dồn Sát Thương)", "KillAura")
SH.AddSettingToggle(p1, "Gom Quái (Bring Mobs)", "BringMobs")

SH.AddQueueToggle(p2, "Auto Đảo Rồng (Volcano / Egg)", "AutoVolcano")
SH.AddAction(p2, "Bay Tới Dragon Dojo (Nhận Đai Rồng)", Color3.fromRGB(205, 85, 35), function() SH.SetNoclip(true); SH.Fly(CFrame.new(5864, 1208, 875)) end)
SH.AddAction(p2, "Bay Tới Lò Rèn Dragon (Chế Tạo)", Color3.fromRGB(185, 60, 30), function() SH.SetNoclip(true); SH.Fly(CFrame.new(5835, 1208, 920)) end)
SH.AddQueueToggle(p2, "Auto Đảo Kitsune (Nhặt Ember)", "AutoKitsune")
SH.AddSettingToggle(p2, "Auto Nhặt Trái & Cất Rương", "AutoFruit")
SH.AddSettingToggle(p2, "Auto Nhặt Rương (Chest)", "AutoChest")

SH.AddQueueToggle(p3, "Auto Săn Elite (Yama) + Hop", "AutoYamaElite", function(v) getgenv().SBX_YamaElite = v end)
SH.AddAction(p3, "Bay Tới Chỗ Rút Kiếm Yama (Hydra)", Color3.fromRGB(190, 45, 75), function() SH.SetNoclip(true); SH.Fly(CFrame.new(5227, 6, 1110)) end)
SH.AddQueueToggle(p3, "Auto Nhiệm Vụ Saber (Sea 1)", "AutoSaber")
SH.AddQueueToggle(p3, "Auto Nhiệm Vụ Bartilo (Sea 2)", "AutoBartilo")
SH.AddQueueToggle(p3, "Auto Lấy CDK (Cursed Dual Katana)", "AutoCDK")
SH.AddQueueToggle(p3, "Auto Lấy Soul Guitar", "AutoSoulGuitar")
SH.AddQueueToggle(p3, "Auto Lấy Haki Quan Sát V2", "AutoKenV2")
SH.AddQueueToggle(p3, "Auto Mirage Island & Blue Gear (V4)", "AutoMirageGear")
SH.AddAction(p3, "Tới Đền Thời Gian (Temple V4)", Color3.fromRGB(145, 75, 210), function() SH.SetNoclip(true); SH.Fly(CFrame.new(28286, 14896, 102)) end)
local SH = getgenv().SandboxHub
if not SH or not SH.UI then warn("Hãy chạy Khung 1 đến 7 trước!") return end

local p4 = SH.MakePage("Raid, Sea & Shop")
local p5 = SH.MakePage("Settings & Hitbox")

SH.AddQueueToggle(p4, "Auto Raid (Đi Ải & Thức Tỉnh)", "AutoRaid")
local chips = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }
local cIdx = 1
local chipB = SH.AddAction(p4, "Chọn Chip Raid: Flame", Color3.fromRGB(195, 95, 30), function() end)
chipB.MouseButton1Click:Connect(function() cIdx = (cIdx % #chips) + 1; SH.SelectedChip = chips[cIdx]; chipB.Text = "Chọn Chip Raid: " .. SH.SelectedChip end)
SH.AddQueueToggle(p4, "Auto Săn Boss (All Boss)", "FarmBoss")
SH.AddQueueToggle(p4, "Auto Sea Event (Săn Quái Biển)", "SeaEvent")
SH.AddSettingToggle(p4, "Auto Mua Trái Hiếm (Stock)", "AutoBuyStock")
SH.AddAction(p4, "Mua All Haki + Geppo + Soru + Ken", Color3.fromRGB(40, 115, 195), function()
	pcall(function() local c = SH.CommF(); c:InvokeServer("BuyHaki", "Geppo"); c:InvokeServer("BuyHaki", "Buso"); c:InvokeServer("BuyHaki", "Soru"); c:InvokeServer("KenTalk", "Buy") end)
end)
SH.AddAction(p4, "Đổi Tộc Ngẫu Nhiên (3,000 Frag)", Color3.fromRGB(185, 115, 25), function() pcall(function() SH.CommF():InvokeServer("BlackbeardReward", "Reroll", "2") end) end)

-- Custom Hitbox (Đối thủ 10x10x5 | Bản thân 0.1x0.1x0.2)
SH.AddSettingToggle(p5, "Hitbox Đối Thủ (10x10x5)", "EnemyHitbox")
SH.AddSettingToggle(p5, "Hitbox Bản Thân (0.1x0.1x0.2)", "SelfShrink")

local wepB = SH.AddAction(p5, "Vũ Khí Mặc Định: Melee", Color3.fromRGB(70, 55, 115), function() end)
wepB.MouseButton1Click:Connect(function()
	local ord = { Melee = "Sword", Sword = "Blox Fruit", ["Blox Fruit"] = "Melee" }
	SH.Weapon = ord[SH.Weapon] or "Melee"; wepB.Text = "Vũ Khí Mặc Định: " .. SH.Weapon
end)
SH.AddSettingToggle(p5, "Auto Cộng Điểm Chỉ Số (Stats)", "AutoStats")
local statB = SH.AddAction(p5, "Chỉ Số Ưu Tiên: Melee", Color3.fromRGB(70, 55, 115), function() end)
statB.MouseButton1Click:Connect(function()
	local ord = { Melee = "Defense", Defense = "Sword", Sword = "Gun", Gun = "Demon Fruit", ["Demon Fruit"] = "Melee" }
	SH.StatTarget = ord[SH.StatTarget] or "Melee"; statB.Text = "Chỉ Số Ưu Tiên: " .. SH.StatTarget
end)
SH.AddSettingToggle(p5, "Đi Trên Mặt Nước (Mặc Định BẬT)", "WalkWater")
SH.AddSettingToggle(p5, "Tự Bật Haki Vũ Trang (Mặc Định BẬT)", "AutoHaki")
SH.AddSettingToggle(p5, "Tự Bật Tộc V3 & V4", "AutoV3V4")
SH.AddSettingToggle(p5, "Đánh Nhanh Fast Attack (Mặc Định BẬT)", "FastAttack")
SH.AddSettingToggle(p5, "ESP Định Vị Trái Ác Quỷ", "ESP_Fruits")
SH.AddSettingToggle(p5, "ESP Định Vị Rương Báu", "ESP_Chests")
SH.AddSettingToggle(p5, "ESP Định Vị Người Chơi", "ESP_Players")

local spdLbl = Instance.new("TextLabel", p5)
spdLbl.Size = UDim2.new(0.98, 0, 0, 22); spdLbl.BackgroundTransparency = 1
spdLbl.Text = "Tốc Độ Đánh: 300 (Mặc định 300 / Max 500)"; spdLbl.TextColor3 = Color3.fromRGB(255, 215, 70); spdLbl.Font = Enum.Font.GothamBold; spdLbl.TextSize = 11
SH.AddAction(p5, "Tăng Tốc Đánh (+50)", Color3.fromRGB(35, 140, 80), function()
	SH.AttackSpeed = math.min(500, SH.AttackSpeed + 50); spdLbl.Text = "Tốc Độ Đánh: " .. SH.AttackSpeed .. " (Mặc định 300 / Max 500)"
end)
SH.AddAction(p5, "Giảm Tốc Đánh (-50)", Color3.fromRGB(175, 50, 50), function()
	SH.AttackSpeed = math.max(50, SH.AttackSpeed - 50); spdLbl.Text = "Tốc Độ Đánh: " .. SH.AttackSpeed .. " (Mặc định 300 / Max 500)"
end)

local flyLbl = Instance.new("TextLabel", p5)
flyLbl.Size = UDim2.new(0.98, 0, 0, 22); flyLbl.BackgroundTransparency = 1
flyLbl.Text = "Tốc Độ Bay: 340 | Cao Độ Đánh: 14"; flyLbl.TextColor3 = Color3.fromRGB(120, 220, 255); flyLbl.Font = Enum.Font.GothamBold; flyLbl.TextSize = 11
SH.AddAction(p5, "Tăng Tốc Bay (+30)", Color3.fromRGB(45, 115, 185), function()
	SH.FlySpeed = math.min(450, SH.FlySpeed + 30); flyLbl.Text = "Tốc Độ Bay: " .. SH.FlySpeed .. " | Cao Độ Đánh: " .. SH.HoverHeight
end)
SH.AddAction(p5, "Khôi Phục Tất Cả Cài Đặt Mặc Định", Color3.fromRGB(205, 120, 30), function()
	SH.ResetDefaultSettings()
	wepB.Text = "Vũ Khí Mặc Định: Melee"; spdLbl.Text = "Tốc Độ Đánh: 300 (Mặc định 300 / Max 500)"; flyLbl.Text = "Tốc Độ Bay: 340 | Cao Độ Đánh: 14"
	for _, fn in ipairs(SH.UI.Refreshes) do fn() end
end)

for i, name in ipairs({ "Farm & Aura", "Volcano/Dragon", "Nhiệm Vụ Ẩn", "Raid, Sea & Shop", "Settings & Hitbox" }) do
	local tb = Instance.new("TextButton", SH.UI.TabBar)
	tb.Size = UDim2.new(0.9, 0, 0, 38); tb.Position = UDim2.new(0.05, 0, 0, 8 + (i - 1) * 44)
	tb.Text = name; tb.Font = Enum.Font.GothamBold; tb.TextSize = 10; tb.TextColor3 = Color3.new(1, 1, 1)
	tb.BackgroundColor3 = (i == 1) and Color3.fromRGB(0, 155, 220) or Color3.fromRGB(34, 38, 50)
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
	SH.UI.TabBtns[name] = tb

	tb.MouseButton1Click:Connect(function()
		for k, page in pairs(SH.UI.Pages) do page.Visible = (k == name) end
		for k, btn in pairs(SH.UI.TabBtns) do btn.BackgroundColor3 = (k == name) and Color3.fromRGB(0, 155, 220) or Color3.fromRGB(34, 38, 50) end
	end)
end

task.spawn(function()
	while task.wait(0.3) do
		if #SH.TaskQueue > 0 then
			SH.UI.QueueBar.Text = "  Thứ tự đang chạy: " .. table.concat(SH.TaskQueue, "  ->  ")
			SH.UI.QueueBar.TextColor3 = Color3.fromRGB(100, 245, 150)
		else
			SH.UI.QueueBar.Text = "  Thứ tự thực hiện: Trống (Hãy bật nhiệm vụ theo thứ tự bạn muốn)"
			SH.UI.QueueBar.TextColor3 = Color3.fromRGB(255, 215, 75)
		end
		for _, fn in ipairs(SH.UI.Refreshes) do fn() end
	end
end)

if SH.AutoYamaElite then
	SH.UI.Pages["Nhiệm Vụ Ẩn"].Visible = true
	SH.UI.TabBtns["Nhiệm Vụ Ẩn"].BackgroundColor3 = Color3.fromRGB(0, 155, 220)
	SH.UI.TabBtns["Farm & Aura"].BackgroundColor3 = Color3.fromRGB(34, 38, 50)
else
	SH.UI.Pages["Farm & Aura"].Visible = true
end
