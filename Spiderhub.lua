-- ============================================================================
-- SPIDER HUB - PARTE 1/5: INICIALIZACAO, TEMA, ESTADO E HELPERS
-- ============================================================================

repeat
	task.wait()
until game and game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

pcall(function()
	if CoreGui:FindFirstChild("SpiderHub_GUI") then
		CoreGui.SpiderHub_GUI:Destroy()
	end
end)
pcall(function()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg and pg:FindFirstChild("SpiderHub_GUI") then
		pg.SpiderHub_GUI:Destroy()
	end
end)

local Theme = {
	Bg = Color3.fromRGB(10, 8, 16),
	Panel = Color3.fromRGB(16, 12, 26),
	Card = Color3.fromRGB(22, 17, 36),
	CardHover = Color3.fromRGB(32, 24, 52),
	Accent = Color3.fromRGB(168, 85, 247),
	AccentSoft = Color3.fromRGB(216, 180, 254),
	AccentDark = Color3.fromRGB(88, 28, 135),
	Text = Color3.fromRGB(248, 246, 255),
	Muted = Color3.fromRGB(168, 160, 190),
	Border = Color3.fromRGB(58, 36, 92),
	Off = Color3.fromRGB(36, 30, 52),
	Success = Color3.fromRGB(120, 255, 190),
	Danger = Color3.fromRGB(255, 95, 130),
}

local State = {
	NormalSpeed = 60,
	CarrySpeed = 30,
	LaggerSpeed = 15,
	LaggerCarrySpeed = 24.5,

	SpeedCarryMode = false,
	LaggerMode = false,
	LaggerPhase = 0,

	AutoBatEnabled = false,
	AutoSwingEnabled = true,
	BatCounterEnabled = false,
	MedusaCounterEnabled = false,
	MedusaLastUsed = 0,
	MedusaCooldown = 25,
	SafeHpThreshold = 35,
	MaxBatDistance = 85,
	StopBatAfterSwing = false,

	AutoLeftEnabled = false,
	AutoRightEnabled = false,
	AntiRagdollEnabled = false,
	UnwalkEnabled = false,
	InfJumpEnabled = false,

	AutoTPDownEnabled = false,
	AutoTPDownHeight = 20,

	AutoGrabEnabled = false,
	GrabRadius = 12,
	GrabDuration = 1.3,
	IsGrabbing = false,
	GrabStartTime = 0,
	LastGrabTick = 0,
	LastGrabStatus = "IDLE",
	LastGrabTime = 0,

	FpsBoostEnabled = false,
	AntiLagEnabled = false,
	SkyTheme = "Off",

	UiLocked = false,
	GuiVisible = true,
	LastMoveDir = Vector3.new(0, 0, 0),
}

local Paths = {
	L1 = Vector3.new(-476.47, -6.28, 92.73),
	L2 = Vector3.new(-483.12, -4.95, 94.81),
	R1 = Vector3.new(-476.16, -6.52, 25.62),
	R2 = Vector3.new(-483.06, -5.03, 25.48),
}

local MoveKeys = {
	[Enum.KeyCode.W] = true,
	[Enum.KeyCode.A] = true,
	[Enum.KeyCode.S] = true,
	[Enum.KeyCode.D] = true,
	[Enum.KeyCode.Up] = true,
	[Enum.KeyCode.Left] = true,
	[Enum.KeyCode.Down] = true,
	[Enum.KeyCode.Right] = true,
}

local Connections = {}
local UIRefs = {}

local function bindConn(name, conn)
	if Connections[name] then
		pcall(function()
			Connections[name]:Disconnect()
		end)
		Connections[name] = nil
	end
	Connections[name] = conn
	return conn
end

local function getChar()
	return LocalPlayer.Character
end

local function getHum(char)
	local c = char or getChar()
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function getRoot(char)
	local c = char or getChar()
	if not c then
		return nil
	end
	return c:FindFirstChild("HumanoidRootPart")
		or c:FindFirstChild("Torso")
		or c:FindFirstChild("UpperTorso")
end

local function isRagdolled(hum)
	if not hum then
		return true
	end
	local st = hum:GetState()
	return hum.PlatformStand
		or st == Enum.HumanoidStateType.Physics
		or st == Enum.HumanoidStateType.Ragdoll
		or st == Enum.HumanoidStateType.FallingDown
end

local function getActiveSpeed()
	if State.LaggerMode then
		return (State.LaggerPhase == 2 or State.SpeedCarryMode) and State.LaggerCarrySpeed or State.LaggerSpeed
	end
	if State.SpeedCarryMode then
		return State.CarrySpeed
	end
	return State.NormalSpeed
end

local function refreshModeLabel()
	if not UIRefs.ModeLabel then
		return
	end
	if State.LaggerMode then
		UIRefs.ModeLabel.Text = (State.LaggerPhase == 2 or State.SpeedCarryMode) and "Lagger Carry" or "Lagger"
	elseif State.SpeedCarryMode then
		UIRefs.ModeLabel.Text = "Carry"
	else
		UIRefs.ModeLabel.Text = "Normal"
	end
end

local function syncToggleVisuals()
	if UIRefs.SetAutoLeft then UIRefs.SetAutoLeft(State.AutoLeftEnabled) end
	if UIRefs.SetAutoRight then UIRefs.SetAutoRight(State.AutoRightEnabled) end
	if UIRefs.SetAutoBat then UIRefs.SetAutoBat(State.AutoBatEnabled) end
	if UIRefs.SetStopBatAfterSwing then UIRefs.SetStopBatAfterSwing(State.StopBatAfterSwing) end
	if UIRefs.SetInfJump then UIRefs.SetInfJump(State.InfJumpEnabled) end
	if UIRefs.SetAntiRagdoll then UIRefs.SetAntiRagdoll(State.AntiRagdollEnabled) end
	if UIRefs.SetUnwalk then UIRefs.SetUnwalk(State.UnwalkEnabled) end
	if UIRefs.SetBatCounter then UIRefs.SetBatCounter(State.BatCounterEnabled) end
	if UIRefs.SetMedusaCounter then UIRefs.SetMedusaCounter(State.MedusaCounterEnabled) end
	if UIRefs.SetAutoGrab then UIRefs.SetAutoGrab(State.AutoGrabEnabled) end
	if UIRefs.SetAutoTPDown then UIRefs.SetAutoTPDown(State.AutoTPDownEnabled) end
	if UIRefs.SetFpsBoost then UIRefs.SetFpsBoost(State.FpsBoostEnabled) end
	if UIRefs.SetAntiLag then UIRefs.SetAntiLag(State.AntiLagEnabled) end
	refreshModeLabel()
end
-- ============================================================================
-- SPIDER HUB - PARTE 2/5: MODULO DE MOVIMENTO
-- ============================================================================

local autoPathPhase = 1

local function stopAutoPath()
	State.AutoLeftEnabled = false
	State.AutoRightEnabled = false
	autoPathPhase = 1
	if Connections.AutoPath then
		Connections.AutoPath:Disconnect()
		Connections.AutoPath = nil
	end
	local hum = getHum()
	if hum then
		pcall(function()
			hum:Move(Vector3.zero, false)
		end)
	end
	syncToggleVisuals()
end

local function startAutoPath(direction)
	stopAutoPath()
	autoPathPhase = 1
	if direction == "Left" then
		State.AutoLeftEnabled = true
	elseif direction == "Right" then
		State.AutoRightEnabled = true
	else
		return
	end
	syncToggleVisuals()

	local p1 = direction == "Left" and Paths.L1 or Paths.R1
	local p2 = direction == "Left" and Paths.L2 or Paths.R2

	Connections.AutoPath = RunService.Heartbeat:Connect(function()
		local active = (direction == "Left" and State.AutoLeftEnabled) or (direction == "Right" and State.AutoRightEnabled)
		if not active then
			stopAutoPath()
			return
		end

		local root = getRoot()
		local hum = getHum()
		if not root or not hum then
			return
		end
		if isRagdolled(hum) then
			pcall(function()
				hum:Move(Vector3.zero, false)
			end)
			return
		end

		local target = (autoPathPhase == 1) and p1 or p2
		local flatTarget = Vector3.new(target.X, root.Position.Y, target.Z)
		local delta = flatTarget - root.Position

		if delta.Magnitude < 1.2 then
			if autoPathPhase == 1 then
				autoPathPhase = 2
			else
				stopAutoPath()
				return
			end
		end

		local dir = delta.Magnitude > 0.01 and delta.Unit or Vector3.zero
		local spd = State.NormalSpeed
		pcall(function()
			hum:Move(dir, false)
			root.AssemblyLinearVelocity = Vector3.new(dir.X * spd, root.AssemblyLinearVelocity.Y, dir.Z * spd)
		end)
	end)
end

local function runDrop()
	local char = getChar()
	local root = getRoot(char)
	if not char or not root then
		return
	end

	pcall(function()
		root.AssemblyLinearVelocity = Vector3.new(0, 140, 0)
	end)
	task.delay(0.18, function()
		local r = getRoot()
		if not r then
			return
		end
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { getChar() }
		params.FilterType = Enum.RaycastFilterType.Exclude
		local hit = Workspace:Raycast(r.Position, Vector3.new(0, -1500, 0), params)
		if hit then
			local hum = getHum()
			local off = (hum and hum.HipHeight or 2) + (r.Size.Y * 0.5)
			pcall(function()
				r.CFrame = CFrame.new(r.Position.X, hit.Position.Y + off, r.Position.Z)
				r.AssemblyLinearVelocity = Vector3.zero
			end)
		end
	end)
end

local function runTPDown(force)
	local char = getChar()
	local root = getRoot(char)
	local hum = getHum(char)
	if not char or not root or not hum then
		return
	end

	if not force then
		if hum.FloorMaterial ~= Enum.Material.Air then
			return
		end
		if root.Position.Y < State.AutoTPDownHeight then
			return
		end
	end

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { char }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hit = Workspace:Raycast(root.Position, Vector3.new(0, -1500, 0), params)
	local targetY = hit and (hit.Position.Y + hum.HipHeight + (root.Size.Y * 0.5)) or -7
	local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()

	pcall(function()
		root.CFrame = CFrame.new(root.Position.X, targetY, root.Position.Z) * CFrame.Angles(0, yaw, 0)
		root.AssemblyLinearVelocity = Vector3.zero
	end)
end

local savedAnimate = nil
local function setUnwalk(enabled)
	State.UnwalkEnabled = enabled
	local char = getChar()
	if not char then
		return
	end
	local hum = getHum(char)
	if enabled then
		if hum then
			for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
				pcall(function()
					track:Stop()
				end)
			end
		end
		local anim = char:FindFirstChild("Animate")
		if anim then
			savedAnimate = anim:Clone()
			anim:Destroy()
		end
	elseif savedAnimate and not char:FindFirstChild("Animate") then
		savedAnimate:Clone().Parent = char
		savedAnimate = nil
	end
	syncToggleVisuals()
end

bindConn("SpiderInfJump", UserInputService.JumpRequest:Connect(function()
	if not State.InfJumpEnabled then
		return
	end
	local root = getRoot()
	if root then
		pcall(function()
			root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 55, root.AssemblyLinearVelocity.Z)
		end)
	end
end))
-- ============================================================================
-- SPIDER HUB - PARTE 3/5: MODULO DE COMBATE E DEFESA (AUTO BAT SEGURO)
-- ============================================================================

local function findCombatTool(keyword)
	local char = getChar()
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	local containers = { char, bp }
	for _, container in ipairs(containers) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") then
					local low = item.Name:lower()
					if keyword then
						if low:find(keyword) then
							return item
						end
					elseif low:find("bat") or low:find("slap") then
						return item
					end
				end
			end
		end
	end
	return nil
end

local function swingTool(tool)
	if not tool then
		return
	end
	local char = getChar()
	local hum = getHum(char)
	if char and hum and tool.Parent ~= char then
		pcall(function()
			hum:EquipTool(tool)
		end)
	end
	pcall(function()
		tool:Activate()
	end)
end

local function getSafeClosestTarget(maxDist)
	local myRoot = getRoot()
	local myChar = getChar()
	if not myRoot then
		return nil
	end

	local bestRoot = nil
	local bestDist = maxDist or 85

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and plr.Character ~= myChar then
			local hum = getHum(plr.Character)
			local tRoot = getRoot(plr.Character)
			if hum and tRoot and hum.Health > 0 then
				local d = (tRoot.Position - myRoot.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestRoot = tRoot
				end
			end
		end
	end

	return bestRoot
end

local function setAutoBat(enabled)
	State.AutoBatEnabled = enabled
	local hum = getHum()
	if hum then
		hum.AutoRotate = not enabled
	end

	if Connections.BatAimbot then
		Connections.BatAimbot:Disconnect()
		Connections.BatAimbot = nil
	end

	if not enabled then
		local root = getRoot()
		if root then
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
			end)
		end
		syncToggleVisuals()
		return
	end

	if State.AutoLeftEnabled or State.AutoRightEnabled then
		stopAutoPath()
	end

	Connections.BatAimbot = RunService.Heartbeat:Connect(function()
		if not State.AutoBatEnabled then
			return
		end

		local char = getChar()
		local root = getRoot(char)
		local h = getHum(char)
		if not char or not root or not h or h.Health <= 0 then
			setAutoBat(false)
			return
		end

		if h.Health <= State.SafeHpThreshold then
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.new(-root.CFrame.LookVector.X * 45, 55, -root.CFrame.LookVector.Z * 45)
			end)
			setAutoBat(false)
			return
		end

		local target = getSafeClosestTarget(State.MaxBatDistance)
		if not target then
			return
		end

		local tVel = target.AssemblyLinearVelocity
		local predictPos = target.Position + (tVel * 0.12)
		local flatDiff = Vector3.new(predictPos.X - root.Position.X, 0, predictPos.Z - root.Position.Z)
		local dist = flatDiff.Magnitude
		local flatDir = dist > 0.05 and flatDiff.Unit or Vector3.zero

		local desiredY = math.max(target.Position.Y + 2.5, root.Position.Y)
		local yVel = math.clamp((desiredY - root.Position.Y) * 14, -35, 65)
		local moveSpeed = dist > 6 and 52 or 34

		pcall(function()
			root.AssemblyLinearVelocity = Vector3.new(flatDir.X * moveSpeed, yVel, flatDir.Z * moveSpeed)
			root.CFrame = CFrame.lookAt(root.Position, Vector3.new(predictPos.X, root.Position.Y, predictPos.Z))
		end)

		local bat = char:FindFirstChildOfClass("Tool") or findCombatTool()
		if State.AutoSwingEnabled and bat and dist <= 12 then
			swingTool(bat)
			if State.StopBatAfterSwing then
				task.delay(0.15, function()
					if State.AutoBatEnabled then
						setAutoBat(false)
					end
				end)
			end
		end
	end)

	syncToggleVisuals()
end

local function triggerMedusaCounter()
	if not State.MedusaCounterEnabled then
		return
	end
	if (os.clock() - State.MedusaLastUsed) < State.MedusaCooldown then
		return
	end
	local med = findCombatTool("medusa") or findCombatTool("head") or findCombatTool("stone")
	if med then
		State.MedusaLastUsed = os.clock()
		swingTool(med)
	end
end

local function hookMedusaCharacter(char)
	if not char then
		return
	end
	local function watchPart(part)
		if part:IsA("BasePart") then
			part:GetPropertyChangedSignal("Anchored"):Connect(function()
				if part.Anchored and part.Transparency == 1 then
					triggerMedusaCounter()
				end
			end)
		end
	end
	for _, desc in ipairs(char:GetDescendants()) do
		watchPart(desc)
	end
	char.DescendantAdded:Connect(watchPart)
end
-- ============================================================================
-- SPIDER HUB - PARTE 4/5: AUTO STEAL / GRAB E MODULOS VISUAIS
-- ============================================================================

local activeGrabPrompt = nil

local function getPromptWorldPos(prompt)
	local parent = prompt.Parent
	if not parent then
		return nil
	end
	if parent:IsA("BasePart") then
		return parent.Position
	elseif parent:IsA("Attachment") then
		return parent.WorldPosition
	elseif parent:IsA("Model") then
		if parent.PrimaryPart then
			return parent.PrimaryPart.Position
		end
		local part = parent:FindFirstChildWhichIsA("BasePart", true)
		return part and part.Position or nil
	end
	return nil
end

local function scorePrompt(prompt)
	local text = ((prompt.ActionText or "") .. " " .. (prompt.ObjectText or "") .. " " .. (prompt.Name or "")):lower()
	if text:find("steal") or text:find("grab") or text:find("take") or text:find("collect") or text:find("roub") or text:find("peg") then
		return 100
	end
	return 10
end

local function findBestGrabPrompt(root)
	local bestPrompt = nil
	local bestScore = -1
	local bestDist = State.GrabRadius

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			local pos = getPromptWorldPos(desc)
			if pos then
				local d = (pos - root.Position).Magnitude
				if d <= State.GrabRadius then
					local sc = scorePrompt(desc)
					if sc > bestScore or (sc == bestScore and d < bestDist) then
						bestScore = sc
						bestDist = d
						bestPrompt = desc
					end
				end
			end
		end
	end

	return bestPrompt
end

local function holdAndGrabPrompt(prompt)
	if not prompt or not prompt.Parent or not prompt.Enabled then
		return
	end

	State.IsGrabbing = true
	State.GrabStartTime = os.clock()
	local holdTime = math.max(prompt.HoldDuration or 0, 0.15)
	State.GrabDuration = holdTime
	State.LastGrabStatus = "GRABBING"
	State.LastGrabTime = os.clock()

	pcall(function()
		prompt:InputHoldBegin()
	end)

	if typeof(fireproximityprompt) == "function" then
		pcall(function()
			fireproximityprompt(prompt)
		end)
	end

	task.wait(holdTime)

	pcall(function()
		prompt:InputHoldEnd()
	end)

	if prompt.Parent and prompt.Enabled then
		task.wait(0.08)
		if typeof(fireproximityprompt) == "function" then
			pcall(function()
				fireproximityprompt(prompt)
			end)
		end
	end

	State.IsGrabbing = false
	State.LastGrabStatus = "DONE"
	State.LastGrabTime = os.clock()
	activeGrabPrompt = nil
end

local function stepAutoGrab()
	if not State.AutoGrabEnabled or State.IsGrabbing then
		return
	end

	local now = os.clock()
	if (now - State.LastGrabTick) < 0.12 then
		return
	end

	local root = getRoot()
	if not root then
		return
	end

	local prompt = findBestGrabPrompt(root)
	if prompt and prompt ~= activeGrabPrompt then
		State.LastGrabTick = now
		activeGrabPrompt = prompt
		task.spawn(function()
			holdAndGrabPrompt(prompt)
		end)
	end
end

local SkyPresets = {
	["Off"] = { ClockTime = 14, Brightness = 2, Ambient = Color3.fromRGB(127, 127, 127), OutdoorAmbient = Color3.fromRGB(127, 127, 127) },
	["Night"] = { ClockTime = 22.5, Brightness = 1.6, Ambient = Color3.fromRGB(80, 75, 110), OutdoorAmbient = Color3.fromRGB(90, 85, 125) },
	["Galaxy"] = { ClockTime = 0, Brightness = 1.8, Ambient = Color3.fromRGB(95, 65, 145), OutdoorAmbient = Color3.fromRGB(115, 75, 175) },
	["Cyber"] = { ClockTime = 21, Brightness = 2.2, Ambient = Color3.fromRGB(85, 125, 175), OutdoorAmbient = Color3.fromRGB(105, 145, 195) },
	["Sakura"] = { ClockTime = 16.5, Brightness = 2.6, Ambient = Color3.fromRGB(185, 130, 165), OutdoorAmbient = Color3.fromRGB(205, 145, 180) },
	["Blood Moon"] = { ClockTime = 23, Brightness = 1.5, Ambient = Color3.fromRGB(140, 40, 45), OutdoorAmbient = Color3.fromRGB(165, 45, 50) },
	["Arctic"] = { ClockTime = 10, Brightness = 3.0, Ambient = Color3.fromRGB(195, 220, 235), OutdoorAmbient = Color3.fromRGB(210, 230, 245) },
}
local SkyOrder = { "Off", "Night", "Galaxy", "Cyber", "Sakura", "Blood Moon", "Arctic" }

local function applySkyTheme(name)
	State.SkyTheme = name
	local preset = SkyPresets[name] or SkyPresets["Off"]
	pcall(function()
		Lighting.ClockTime = preset.ClockTime
		Lighting.Brightness = preset.Brightness
		Lighting.Ambient = preset.Ambient
		Lighting.OutdoorAmbient = preset.OutdoorAmbient
	end)
	if UIRefs.SkyValueLabel then
		UIRefs.SkyValueLabel.Text = name
	end
end

local function applyOptimizations()
	if State.FpsBoostEnabled or State.AntiLagEnabled then
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 1e6
		end)
	end
	if State.FpsBoostEnabled and Camera then
		Camera.FieldOfView = 105
	elseif Camera then
		Camera.FieldOfView = 70
	end
end
-- ============================================================================
-- SPIDER HUB - PARTE 5/5: LOOP PRINCIPAL, INTERFACE E ATALHOS
-- ============================================================================

bindConn("SpiderMainLoop", RunService.RenderStepped:Connect(function()
	local char = getChar()
	local hum = getHum(char)
	local root = getRoot(char)

	if char and hum and root then
		if State.AntiRagdollEnabled or State.BatCounterEnabled then
			if isRagdolled(hum) then
				if State.AntiRagdollEnabled then
					pcall(function()
						hum.PlatformStand = false
						hum:ChangeState(Enum.HumanoidStateType.GettingUp)
					end)
				end
				if State.BatCounterEnabled then
					local bat = findCombatTool()
					if bat then
						swingTool(bat)
					end
				end
			end
		end

		if not State.AutoBatEnabled and not State.AutoLeftEnabled and not State.AutoRightEnabled and not isRagdolled(hum) then
			local moveDir = hum.MoveDirection
			local spd = getActiveSpeed()
			if moveDir.Magnitude > 0.01 then
				State.LastMoveDir = moveDir
				pcall(function()
					root.AssemblyLinearVelocity = Vector3.new(moveDir.X * spd, root.AssemblyLinearVelocity.Y, moveDir.Z * spd)
				end)
			elseif State.AntiRagdollEnabled and State.LastMoveDir.Magnitude > 0.01 then
				local held = false
				for key in pairs(MoveKeys) do
					if UserInputService:IsKeyDown(key) then
						held = true
						break
					end
				end
				if held then
					pcall(function()
						root.AssemblyLinearVelocity = Vector3.new(State.LastMoveDir.X * spd, root.AssemblyLinearVelocity.Y, State.LastMoveDir.Z * spd)
					end)
				end
			end
		end

		if State.AutoTPDownEnabled then
			runTPDown(false)
		end

		if UIRefs.SpeedHud then
			local hSpd = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
			UIRefs.SpeedHud.Text = string.format("SPD %.1f", hSpd < 0.05 and 0 or hSpd)
		end
	end

	stepAutoGrab()
	applyOptimizations()

	if UIRefs.ProgressFill and UIRefs.ProgressStatus then
		local pct = 0
		local statusText = State.AutoGrabEnabled and "READY" or "IDLE"
		local barColor = Theme.Accent

		if State.IsGrabbing then
			pct = math.clamp((os.clock() - State.GrabStartTime) / math.max(State.GrabDuration, 0.1), 0.1, 1)
			statusText = "GRABBING"
			barColor = Theme.AccentSoft
		elseif (os.clock() - State.LastGrabTime) < 1.2 and State.LastGrabStatus == "DONE" then
			pct = 1
			statusText = "DONE"
			barColor = Theme.Success
		end

		UIRefs.ProgressFill.Size = UDim2.new(pct, 0, 1, 0)
		UIRefs.ProgressFill.BackgroundColor3 = barColor
		UIRefs.ProgressStatus.Text = statusText
		UIRefs.ProgressStatus.TextColor3 = barColor
	end
end))

bindConn("SpiderNoPlayerCollide", RunService.Stepped:Connect(function()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			for _, part in ipairs(plr.Character:GetChildren()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end
	end
end))

local function makeDraggable(frame)
	local dragging = false
	local dragStart = nil
	local startPos = nil

	frame.InputBegan:Connect(function(input)
		if State.UiLocked then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and not State.UiLocked then
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - dragStart
				frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end
	end)
end

local function buildSpiderUI()
	local parentGui = nil
	pcall(function()
		CoreGui.Name = CoreGui.Name
		parentGui = CoreGui
	end)
	if not parentGui then
		parentGui = LocalPlayer:WaitForChild("PlayerGui")
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "SpiderHub_GUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 25
	pcall(function()
		gui.Parent = parentGui
	end)
	if not gui.Parent then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end

	local miniBtn = Instance.new("TextButton")
	miniBtn.Name = "SpiderMini"
	miniBtn.Size = UDim2.fromOffset(148, 36)
	miniBtn.Position = UDim2.fromOffset(24, 24)
	miniBtn.BackgroundColor3 = Theme.Panel
	miniBtn.TextColor3 = Theme.Text
	miniBtn.Font = Enum.Font.GothamBlack
	miniBtn.TextSize = 12
	miniBtn.Text = "SPIDER HUB"
	miniBtn.Visible = false
	miniBtn.Parent = gui
	Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 10)
	local miniStroke = Instance.new("UIStroke", miniBtn)
	miniStroke.Color = Theme.Accent
	miniStroke.Thickness = 1.4
	makeDraggable(miniBtn)

	local main = Instance.new("Frame")
	main.Name = "SpiderMain"
	main.Size = UDim2.fromOffset(370, 460)
	main.Position = UDim2.fromOffset(24, 70)
	main.BackgroundColor3 = Theme.Bg
	main.BorderSizePixel = 0
	main.Parent = gui
	Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
	local mainStroke = Instance.new("UIStroke", main)
	mainStroke.Color = Theme.Accent
	mainStroke.Thickness = 1.5
	makeDraggable(main)

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 48)
	header.BackgroundColor3 = Theme.Panel
	header.BorderSizePixel = 0
	header.Parent = main
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0.55, 0, 0, 22)
	titleLbl.Position = UDim2.fromOffset(14, 5)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "SPIDER HUB"
	titleLbl.TextColor3 = Theme.Text
	titleLbl.Font = Enum.Font.GothamBlack
	titleLbl.TextSize = 15
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = header

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(0.55, 0, 0, 15)
	subLbl.Position = UDim2.fromOffset(14, 27)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = "SPEED • BAT • GRAB • SKY"
	subLbl.TextColor3 = Theme.AccentSoft
	subLbl.Font = Enum.Font.GothamBold
	subLbl.TextSize = 9
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.Parent = header

	local speedHud = Instance.new("TextLabel")
	speedHud.Size = UDim2.fromOffset(74, 24)
	speedHud.Position = UDim2.new(1, -112, 0.5, -12)
	speedHud.BackgroundColor3 = Theme.Card
	speedHud.TextColor3 = Theme.AccentSoft
	speedHud.Font = Enum.Font.GothamBold
	speedHud.TextSize = 10
	speedHud.Text = "SPD 0.0"
	speedHud.Parent = header
	Instance.new("UICorner", speedHud).CornerRadius = UDim.new(0, 7)
	UIRefs.SpeedHud = speedHud

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(26, 24)
	minBtn.Position = UDim2.new(1, -34, 0.5, -12)
	minBtn.BackgroundColor3 = Theme.AccentDark
	minBtn.TextColor3 = Theme.Text
	minBtn.Font = Enum.Font.GothamBlack
	minBtn.TextSize = 14
	minBtn.Text = "-"
	minBtn.Parent = header
	Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7)

	local function setGuiOpen(open)
		State.GuiVisible = open
		main.Visible = open
		miniBtn.Visible = not open
	end

	minBtn.MouseButton1Click:Connect(function()
		setGuiOpen(false)
	end)
	miniBtn.MouseButton1Click:Connect(function()
		setGuiOpen(true)
	end)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -16, 1, -58)
	scroll.Position = UDim2.fromOffset(8, 54)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = Theme.Accent
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Parent = main

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingBottom = UDim.new(0, 12)
	pad.Parent = scroll

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local function addSection(text)
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = nextOrder()
		lbl.Size = UDim2.new(1, -4, 0, 20)
		lbl.BackgroundTransparency = 1
		lbl.Text = text:upper()
		lbl.TextColor3 = Theme.AccentSoft
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 10
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = scroll
	end

	local function addToggle(label, initial, callback)
		local row = Instance.new("TextButton")
		row.LayoutOrder = nextOrder()
		row.Size = UDim2.new(1, -4, 0, 34)
		row.BackgroundColor3 = Theme.Card
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = scroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
		local st = Instance.new("UIStroke", row)
		st.Color = Theme.Border
		st.Thickness = 1

		local txt = Instance.new("TextLabel")
		txt.Size = UDim2.new(0.7, 0, 1, 0)
		txt.Position = UDim2.fromOffset(10, 0)
		txt.BackgroundTransparency = 1
		txt.Text = label
		txt.TextColor3 = Theme.Text
		txt.Font = Enum.Font.GothamBold
		txt.TextSize = 11
		txt.TextXAlignment = Enum.TextXAlignment.Left
		txt.Parent = row

		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.fromOffset(54, 22)
		badge.Position = UDim2.new(1, -62, 0.5, -11)
		badge.Font = Enum.Font.GothamBlack
		badge.TextSize = 10
		badge.Parent = row
		Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

		local current = initial == true
		local function applyVisual(v)
			current = v
			badge.Text = v and "ON" or "OFF"
			badge.BackgroundColor3 = v and Theme.Accent or Theme.Off
			badge.TextColor3 = v and Color3.fromRGB(255, 255, 255) or Theme.Muted
			st.Color = v and Theme.AccentSoft or Theme.Border
		end

		row.MouseButton1Click:Connect(function()
			current = not current
			applyVisual(current)
			if callback then
				callback(current)
			end
		end)

		applyVisual(current)
		return applyVisual
	end

	local function addNumberInput(label, defaultVal, minVal, maxVal, callback)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrder()
		row.Size = UDim2.new(1, -4, 0, 34)
		row.BackgroundColor3 = Theme.Card
		row.BorderSizePixel = 0
		row.Parent = scroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

		local txt = Instance.new("TextLabel")
		txt.Size = UDim2.new(0.62, 0, 1, 0)
		txt.Position = UDim2.fromOffset(10, 0)
		txt.BackgroundTransparency = 1
		txt.Text = label
		txt.TextColor3 = Theme.Text
		txt.Font = Enum.Font.GothamBold
		txt.TextSize = 11
		txt.TextXAlignment = Enum.TextXAlignment.Left
		txt.Parent = row

		local box = Instance.new("TextBox")
		box.Size = UDim2.fromOffset(64, 24)
		box.Position = UDim2.new(1, -72, 0.5, -12)
		box.BackgroundColor3 = Theme.AccentDark
		box.TextColor3 = Theme.Text
		box.Font = Enum.Font.GothamBlack
		box.TextSize = 11
		box.Text = tostring(defaultVal)
		box.ClearTextOnFocus = false
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

		box.FocusLost:Connect(function()
			local num = tonumber(box.Text)
			if num and num >= minVal and num <= maxVal then
				if callback then
					callback(num)
				end
			else
				box.Text = tostring(defaultVal)
			end
		end)
	end

	local function addAction(label, callback)
		local btn = Instance.new("TextButton")
		btn.LayoutOrder = nextOrder()
		btn.Size = UDim2.new(1, -4, 0, 34)
		btn.BackgroundColor3 = Theme.AccentDark
		btn.TextColor3 = Theme.Text
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 11
		btn.Text = label
		btn.Parent = scroll
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
		btn.MouseButton1Click:Connect(function()
			if callback then
				callback()
			end
		end)
	end

	addSection("Speed & Mode")
	addNumberInput("Normal Speed", State.NormalSpeed, 10, 500, function(v) State.NormalSpeed = v end)
	addNumberInput("Carry Speed", State.CarrySpeed, 10, 500, function(v) State.CarrySpeed = v end)
	addNumberInput("Lagger Speed", State.LaggerSpeed, 5, 500, function(v) State.LaggerSpeed = v end)
	addNumberInput("Lagger Carry Speed", State.LaggerCarrySpeed, 5, 500, function(v) State.LaggerCarrySpeed = v end)

	local modeRow = Instance.new("TextButton")
	modeRow.LayoutOrder = nextOrder()
	modeRow.Size = UDim2.new(1, -4, 0, 34)
	modeRow.BackgroundColor3 = Theme.Card
	modeRow.Text = ""
	modeRow.AutoButtonColor = false
	modeRow.Parent = scroll
	Instance.new("UICorner", modeRow).CornerRadius = UDim.new(0, 8)

	local modeTitle = Instance.new("TextLabel")
	modeTitle.Size = UDim2.new(0.5, 0, 1, 0)
	modeTitle.Position = UDim2.fromOffset(10, 0)
	modeTitle.BackgroundTransparency = 1
	modeTitle.Text = "Speed Mode (Q / R)"
	modeTitle.TextColor3 = Theme.Text
	modeTitle.Font = Enum.Font.GothamBold
	modeTitle.TextSize = 11
	modeTitle.TextXAlignment = Enum.TextXAlignment.Left
	modeTitle.Parent = modeRow

	local modeVal = Instance.new("TextLabel")
	modeVal.Size = UDim2.new(0.42, 0, 1, 0)
	modeVal.Position = UDim2.new(0.54, 0, 0, 0)
	modeVal.BackgroundTransparency = 1
	modeVal.Text = "Normal"
	modeVal.TextColor3 = Theme.AccentSoft
	modeVal.Font = Enum.Font.GothamBlack
	modeVal.TextSize = 11
	modeVal.TextXAlignment = Enum.TextXAlignment.Right
	modeVal.Parent = modeRow
	UIRefs.ModeLabel = modeVal

	modeRow.MouseButton1Click:Connect(function()
		State.LaggerMode = false
		State.LaggerPhase = 0
		State.SpeedCarryMode = not State.SpeedCarryMode
		refreshModeLabel()
	end)

	addSection("Bat Aimbot & Counters")
	UIRefs.SetAutoBat = addToggle("Bat Aimbot (E)", false, function(on) setAutoBat(on) end)
	addNumberInput("Safe HP Recuo", State.SafeHpThreshold, 1, 100, function(v) State.SafeHpThreshold = v end)
	addNumberInput("Max Bat Dist", State.MaxBatDistance, 15, 250, function(v) State.MaxBatDistance = v end)
	UIRefs.SetStopBatAfterSwing = addToggle("Stop After Hit", false, function(on) State.StopBatAfterSwing = on end)
	addToggle("Auto Swing", true, function(on) State.AutoSwingEnabled = on end)
	UIRefs.SetBatCounter = addToggle("Bat Counter", false, function(on) State.BatCounterEnabled = on end)
	UIRefs.SetMedusaCounter = addToggle("Medusa Counter", false, function(on)
		State.MedusaCounterEnabled = on
		if on then
			hookMedusaCharacter(getChar())
		end
	end)

	addSection("Movement & Grab")
	UIRefs.SetAutoLeft = addToggle("Auto Left (Z)", false, function(on)
		if on then startAutoPath("Left") else stopAutoPath() end
	end)
	UIRefs.SetAutoRight = addToggle("Auto Right (C)", false, function(on)
		if on then startAutoPath("Right") else stopAutoPath() end
	end)
	UIRefs.SetInfJump = addToggle("Infinite Jump", false, function(on) State.InfJumpEnabled = on end)
	UIRefs.SetAntiRagdoll = addToggle("Anti Ragdoll", false, function(on) State.AntiRagdollEnabled = on end)
	UIRefs.SetUnwalk = addToggle("Unwalk", false, function(on) setUnwalk(on) end)
	UIRefs.SetAutoTPDown = addToggle("Auto TP Down", false, function(on) State.AutoTPDownEnabled = on end)
	addNumberInput("TP Down Height", State.AutoTPDownHeight, 0, 500, function(v) State.AutoTPDownHeight = v end)
	addAction("Drop Brainrot (X)", runDrop)
	addAction("TP Down Now (F)", function() runTPDown(true) end)

	UIRefs.SetAutoGrab = addToggle("Auto Grab / Steal", false, function(on) State.AutoGrabEnabled = on end)
	addNumberInput("Grab Radius", State.GrabRadius, 4, 150, function(v) State.GrabRadius = v end)

	addSection("Visual & Sky")
	UIRefs.SetFpsBoost = addToggle("FPS Boost (FOV 105)", false, function(on) State.FpsBoostEnabled = on end)
	UIRefs.SetAntiLag = addToggle("Anti Lag", false, function(on) State.AntiLagEnabled = on end)

	local skyRow = Instance.new("TextButton")
	skyRow.LayoutOrder = nextOrder()
	skyRow.Size = UDim2.new(1, -4, 0, 34)
	skyRow.BackgroundColor3 = Theme.Card
	skyRow.Text = ""
	skyRow.AutoButtonColor = false
	skyRow.Parent = scroll
	Instance.new("UICorner", skyRow).CornerRadius = UDim.new(0, 8)

	local skyTitle = Instance.new("TextLabel")
	skyTitle.Size = UDim2.new(0.5, 0, 1, 0)
	skyTitle.Position = UDim2.fromOffset(10, 0)
	skyTitle.BackgroundTransparency = 1
	skyTitle.Text = "Sky Theme"
	skyTitle.TextColor3 = Theme.Text
	skyTitle.Font = Enum.Font.GothamBold
	skyTitle.TextSize = 11
	skyTitle.TextXAlignment = Enum.TextXAlignment.Left
	skyTitle.Parent = skyRow

	local skyVal = Instance.new("TextLabel")
	skyVal.Size = UDim2.new(0.42, 0, 1, 0)
	skyVal.Position = UDim2.new(0.54, 0, 0, 0)
	skyVal.BackgroundTransparency = 1
	skyVal.Text = State.SkyTheme
	skyVal.TextColor3 = Theme.AccentSoft
	skyVal.Font = Enum.Font.GothamBlack
	skyVal.TextSize = 11
	skyVal.TextXAlignment = Enum.TextXAlignment.Right
	skyVal.Parent = skyRow
	UIRefs.SkyValueLabel = skyVal

	local skyIdx = 1
	skyRow.MouseButton1Click:Connect(function()
		skyIdx = (skyIdx % #SkyOrder) + 1
		applySkyTheme(SkyOrder[skyIdx])
	end)

	addToggle("Lock GUI Position", false, function(on) State.UiLocked = on end)

	local pb = Instance.new("Frame")
	pb.Name = "SpiderGrabBar"
	pb.Size = UDim2.fromOffset(250, 28)
	pb.Position = UDim2.new(0.5, -125, 1, -46)
	pb.BackgroundColor3 = Theme.Panel
	pb.BorderSizePixel = 0
	pb.Parent = gui
	Instance.new("UICorner", pb).CornerRadius = UDim.new(0, 8)
	local pbStroke = Instance.new("UIStroke", pb)
	pbStroke.Color = Theme.Accent
	pbStroke.Thickness = 1

	local pbStatus = Instance.new("TextLabel")
	pbStatus.Size = UDim2.new(1, -14, 0, 14)
	pbStatus.Position = UDim2.fromOffset(7, 2)
	pbStatus.BackgroundTransparency = 1
	pbStatus.Text = "IDLE"
	pbStatus.TextColor3 = Theme.Text
	pbStatus.Font = Enum.Font.GothamBlack
	pbStatus.TextSize = 9
	pbStatus.TextXAlignment = Enum.TextXAlignment.Left
	pbStatus.Parent = pb
	UIRefs.ProgressStatus = pbStatus

	local pbTrack = Instance.new("Frame")
	pbTrack.Size = UDim2.new(1, -14, 0, 5)
	pbTrack.Position = UDim2.fromOffset(7, 19)
	pbTrack.BackgroundColor3 = Theme.Off
	pbTrack.BorderSizePixel = 0
	pbTrack.Parent = pb
	Instance.new("UICorner", pbTrack).CornerRadius = UDim.new(1, 0)

	local pbFill = Instance.new("Frame")
	pbFill.Size = UDim2.new(0, 0, 1, 0)
	pbFill.BackgroundColor3 = Theme.Accent
	pbFill.BorderSizePixel = 0
	pbFill.Parent = pbTrack
	Instance.new("UICorner", pbFill).CornerRadius = UDim.new(1, 0)
	UIRefs.ProgressFill = pbFill

	local mobileBox = Instance.new("Frame")
	mobileBox.Name = "SpiderQuickButtons"
	mobileBox.Size = UDim2.fromOffset(124, 240)
	mobileBox.Position = UDim2.new(1, -136, 0.25, 0)
	mobileBox.BackgroundTransparency = 1
	mobileBox.Parent = gui
	makeDraggable(mobileBox)

	local quickDefs = {
		{ Text = "BAT", Row = 0, Col = 0, Action = function() setAutoBat(not State.AutoBatEnabled) end },
		{ Text = "DROP", Row = 0, Col = 1, Action = runDrop },
		{ Text = "LEFT", Row = 1, Col = 0, Action = function()
			if State.AutoLeftEnabled then stopAutoPath() else startAutoPath("Left") end
		end },
		{ Text = "RIGHT", Row = 1, Col = 1, Action = function()
			if State.AutoRightEnabled then stopAutoPath() else startAutoPath("Right") end
		end },
		{ Text = "CARRY", Row = 2, Col = 0, Action = function()
			State.LaggerMode = false
			State.LaggerPhase = 0
			State.SpeedCarryMode = not State.SpeedCarryMode
			refreshModeLabel()
		end },
		{ Text = "TP DN", Row = 2, Col = 1, Action = function() runTPDown(true) end },
		{ Text = "LAG", Row = 3, Col = 0, Action = function()
			State.SpeedCarryMode = false
			State.LaggerPhase = (State.LaggerPhase == 1) and 2 or 1
			State.LaggerMode = true
			refreshModeLabel()
		end },
		{ Text = "GRAB", Row = 3, Col = 1, Action = function()
			State.AutoGrabEnabled = not State.AutoGrabEnabled
			syncToggleVisuals()
		end },
	}

	for _, q in ipairs(quickDefs) do
		local qBtn = Instance.new("TextButton")
		qBtn.Size = UDim2.fromOffset(56, 52)
		qBtn.Position = UDim2.fromOffset(q.Col * 64, q.Row * 58)
		qBtn.BackgroundColor3 = Theme.Panel
		qBtn.TextColor3 = Theme.Text
		qBtn.Font = Enum.Font.GothamBlack
		qBtn.TextSize = 10
		qBtn.Text = q.Text
		qBtn.Parent = mobileBox
		Instance.new("UICorner", qBtn).CornerRadius = UDim.new(0, 10)
		local qStroke = Instance.new("UIStroke", qBtn)
		qStroke.Color = Theme.Accent
		qStroke.Thickness = 1.2
		qBtn.MouseButton1Click:Connect(function()
			pcall(q.Action)
		end)
	end

	bindConn("SpiderHotkeys", UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe or UserInputService:GetFocusedTextBox() then
			return
		end
		local kc = input.KeyCode
		if kc == Enum.KeyCode.Q then
			State.LaggerMode = false
			State.LaggerPhase = 0
			State.SpeedCarryMode = not State.SpeedCarryMode
			refreshModeLabel()
		elseif kc == Enum.KeyCode.R then
			State.SpeedCarryMode = false
			State.LaggerPhase = (State.LaggerPhase == 1) and 2 or 1
			State.LaggerMode = true
			refreshModeLabel()
		elseif kc == Enum.KeyCode.E then
			setAutoBat(not State.AutoBatEnabled)
		elseif kc == Enum.KeyCode.Z then
			if State.AutoLeftEnabled then stopAutoPath() else startAutoPath("Left") end
		elseif kc == Enum.KeyCode.C then
			if State.AutoRightEnabled then stopAutoPath() else startAutoPath("Right") end
		elseif kc == Enum.KeyCode.X then
			runDrop()
		elseif kc == Enum.KeyCode.F then
			runTPDown(true)
		elseif kc == Enum.KeyCode.LeftControl then
			setGuiOpen(not State.GuiVisible)
		end
	end))
end

buildSpiderUI()

bindConn("SpiderCharHook", LocalPlayer.CharacterAdded:Connect(function(newChar)
	task.wait(0.25)
	if State.MedusaCounterEnabled then
		hookMedusaCharacter(newChar)
	end
	if State.UnwalkEnabled then
		setUnwalk(true)
	end
	if State.AutoBatEnabled then
		setAutoBat(true)
	end
end))

if getChar() and State.MedusaCounterEnabled then
	hookMedusaCharacter(getChar())
end
