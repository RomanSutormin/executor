-- Client-only cosmetic: creates no server objects, remotes, or character changes.
-- This file does NOT enable script execution in other people's experiences.
-- In a place you can edit, run as a LocalScript in StarterPlayerScripts.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

if not RunService:IsClient() then
	warn("LocalMonster must run on the client, not in a server Script.")
	return
end

local player = Players.LocalPlayer
if not player then
	return
end
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then
	warn("LocalMonster: PlayerGui is not available.")
	return
end

local CONFIG = {
	WalkSpeed = 5,
	MinRadius = 7,
	MaxRadius = 15,
	CatchUpDistance = 45,
	MaxStepUp = 1.5,
	MaxDrop = 2.5,
	ToggleKey = Enum.KeyCode.M,
}

local modelName = "__LocalRoamingMonster_" .. player.UserId
local previous = Workspace:FindFirstChild(modelName)
if previous and previous:GetAttribute("LocalMonsterOwner") == player.UserId then
	previous:Destroy() -- Also disconnects the previous copy through Destroying.
end

local model = Instance.new("Model")
model.Name = modelName
model:SetAttribute("LocalMonsterOwner", player.UserId)

local connections = {}
local parts = {}
local fixedParts = {}
local limbs = {}
local gui
local running = true
local enabled = true
local visible = false
local rng = Random.new()

local function connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(connections, connection)
	return connection
end

local function cleanup(destroying)
	if not running then
		return
	end
	running = false
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
	if gui and gui ~= destroying then
		gui:Destroy()
	end
	gui = nil
	if model ~= destroying then
		model:Destroy()
	end
end

local dark = Color3.fromRGB(25, 28, 34)
local red = Color3.fromRGB(255, 45, 50)
local bone = Color3.fromRGB(210, 204, 185)

local function makePart(name, size, color, className)
	local part = Instance.new(className or "Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.LocalTransparencyModifier = 1 -- Hidden until the first valid ground position.
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = model
	table.insert(parts, part)
	return part
end

local function fixed(name, size, color, offset, className)
	local part = makePart(name, size, color, className)
	table.insert(fixedParts, { part = part, offset = offset })
	return part
end

fixed("Torso", Vector3.new(2.1, 2.1, 1.1), dark, CFrame.new(0, 4.15, 0))
fixed("Hips", Vector3.new(1.7, 0.6, 0.9), dark, CFrame.new(0, 2.9, 0))
fixed("Head", Vector3.new(1.65, 1.65, 1.5), dark, CFrame.new(0, 6.05, -0.1))
fixed("Mouth", Vector3.new(0.95, 0.3, 0.08), red, CFrame.new(0, 5.65, -0.89))
for _, side in ipairs({ -1, 1 }) do
	local eye = fixed("Eye", Vector3.new(0.3, 0.24, 0.12), red, CFrame.new(side * 0.44, 6.24, -0.9))
	eye.Material = Enum.Material.Neon
	fixed("Horn", Vector3.new(0.4, 0.95, 0.55), bone,
		CFrame.new(side * 0.62, 7.18, 0) * CFrame.Angles(0, 0, side * -0.25), "WedgePart")
end
for index = -1, 1 do
	fixed("Tooth", Vector3.new(0.13, 0.21, 0.08), bone, CFrame.new(index * 0.28, 5.72, -0.95))
end

local function limb(name, pivot, size, sign)
	local body = makePart(name, size, dark)
	local entry = {
		pivot = pivot,
		sign = sign,
		pieces = { { part = body, offset = CFrame.new(0, -size.Y / 2, 0) } },
	}
	table.insert(limbs, entry)
	return entry
end

for _, side in ipairs({ -1, 1 }) do
	local leg = limb("Leg", CFrame.new(side * 0.53, 2.7, 0), Vector3.new(0.65, 2.4, 0.7), side)
	table.insert(leg.pieces, {
		part = makePart("Foot", Vector3.new(0.8, 0.3, 1.15), dark),
		offset = CFrame.new(0, -2.55, -0.2),
	})
	local arm = limb("Arm", CFrame.new(side * 1.35, 5.0, 0), Vector3.new(0.6, 2.8, 0.65), -side)
	for finger = -1, 1 do
		table.insert(arm.pieces, {
			part = makePart("Claw", Vector3.new(0.12, 0.5, 0.12), bone),
			offset = CFrame.new(finger * 0.18, -3, -0.14),
		})
	end
end

local function show(value)
	if visible == value then
		return
	end
	visible = value
	for _, part in ipairs(parts) do
		part.LocalTransparencyModifier = value and 0 or 1
	end
end

-- Small touch-friendly controls, kept across character respawns.
gui = Instance.new("ScreenGui")
gui.Name = modelName .. "Controls"
gui.ResetOnSpawn = false
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(220, 82)
panel.Position = UDim2.new(1, -236, 0, 70)
panel.BackgroundColor3 = Color3.fromRGB(23, 25, 31)
panel.BorderSizePixel = 0
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local function button(name, text, position, size)
	local control = Instance.new("TextButton")
	control.Name = name
	control.Text = text
	control.Position = position
	control.Size = size
	control.BackgroundColor3 = Color3.fromRGB(49, 52, 64)
	control.TextColor3 = Color3.fromRGB(245, 245, 245)
	control.Font = Enum.Font.Gotham
	control.TextSize = 14
	control.BorderSizePixel = 0
	control.Parent = panel
	return control
end

local toggleButton = button("Toggle", "Монстр: ВКЛ", UDim2.fromOffset(10, 10), UDim2.fromOffset(164, 32))
local closeButton = button("Close", "×", UDim2.fromOffset(180, 10), UDim2.fromOffset(30, 32))
local caption = Instance.new("TextLabel")
caption.Text = "Только для тебя · M — скрыть"
caption.Size = UDim2.new(1, -16, 0, 24)
caption.Position = UDim2.fromOffset(8, 49)
caption.BackgroundTransparency = 1
caption.TextColor3 = Color3.fromRGB(170, 174, 190)
caption.Font = Enum.Font.Gotham
caption.TextSize = 12
caption.Parent = panel

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true
rayParams.IgnoreWater = false

local function refreshFilter()
	local ignored = { model }
	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		if otherPlayer.Character then
			table.insert(ignored, otherPlayer.Character)
		end
	end
	rayParams.FilterDescendantsInstances = ignored
end

local function groundAt(point, referenceY, depth)
	local hit = Workspace:Raycast(
		Vector3.new(point.X, referenceY + 3, point.Z),
		Vector3.new(0, -(3 + (depth or CONFIG.MaxDrop)), 0),
		rayParams
	)
	if hit and hit.Normal.Y >= 0.65 and hit.Material ~= Enum.Material.Water then
		return hit.Position
	end
	return nil
end

local function clearPath(from, to)
	local delta = to - from
	if delta.Magnitude < 0.001 then
		return true
	end
	local direction = delta + delta.Unit * 0.8
	for _, height in ipairs({ 1.6, 4, 7 }) do
		if Workspace:Raycast(from + Vector3.new(0, height, 0), direction, rayParams) then
			return false
		end
	end
	return true
end

local function randomGround(center, referenceY, depth)
	local angle = rng:NextNumber(0, math.pi * 2)
	local radius = rng:NextNumber(CONFIG.MinRadius, CONFIG.MaxRadius)
	return groundAt(center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius), referenceY, depth)
end

local function findSpawn(root)
	refreshFilter()
	for _ = 1, 12 do
		local candidate = randomGround(root.Position, root.Position.Y, 14)
		if candidate and math.abs(candidate.Y - root.Position.Y) < 10 then
			local sightLine = candidate + Vector3.new(0, 2.5, 0) - root.Position
			local ceiling = Workspace:Raycast(candidate + Vector3.new(0, 0.1, 0), Vector3.new(0, 7.7, 0), rayParams)
			if not ceiling and not Workspace:Raycast(root.Position, sightLine, rayParams) then
				return candidate
			end
		end
	end
	return nil -- No loaded/safe ground: hide and retry, never spawn at the world origin.
end

local position
local waypoint
local yaw = 0
local phase = 0
local walkBlend = 0
local clock = 0
local nextChoice = 0
local retryAt = 0
local nextFilterRefresh = 0
local character

local function resetPosition()
	position = nil
	waypoint = nil
	retryAt = 0
	walkBlend = 0
	show(false)
end

local function toggle()
	enabled = not enabled
	toggleButton.Text = enabled and "Монстр: ВКЛ" or "Монстр: ВЫКЛ"
	resetPosition()
end

local function chooseWaypoint(root)
	for _ = 1, 10 do
		local candidate = randomGround(root.Position, position.Y)
		if candidate then
			local height = candidate.Y - position.Y
			if height <= CONFIG.MaxStepUp and height >= -CONFIG.MaxDrop
				and (candidate - position).Magnitude > 2 and clearPath(position, candidate) then
				return candidate
			end
		end
	end
	return nil
end

local function pose(dt, distance)
	phase = (phase + distance * 2.1) % (math.pi * 2)
	walkBlend += ((distance > 0 and 1 or 0) - walkBlend) * math.min(1, dt * 10)
	local base = CFrame.new(position) * CFrame.Angles(0, yaw, 0)
	local body = base * CFrame.new(0, math.abs(math.sin(phase)) * 0.07 * walkBlend, 0)
	for _, entry in ipairs(fixedParts) do
		entry.part.CFrame = body * entry.offset
	end
	for _, entry in ipairs(limbs) do
		local joint = base * entry.pivot * CFrame.Angles(math.sin(phase) * 0.42 * entry.sign * walkBlend, 0, 0)
		for _, piece in ipairs(entry.pieces) do
			piece.part.CFrame = joint * piece.offset
		end
	end
end

connect(model.Destroying, function() cleanup(model) end)
connect(gui.Destroying, function() cleanup(gui) end)
connect(toggleButton.Activated, toggle)
connect(closeButton.Activated, function() cleanup() end)
connect(UserInputService.InputBegan, function(input, processed)
	if not processed and not UserInputService:GetFocusedTextBox() and input.KeyCode == CONFIG.ToggleKey then
		toggle()
	end
end)
connect(RunService.Heartbeat, function(dt)
	if not running or not enabled then
		return
	end
	clock += dt
	-- Cap movement, but keep retry/idle timers in real elapsed seconds.
	dt = math.min(dt, 0.1)
	if character ~= player.Character then
		character = player.Character
		resetPosition()
	end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or (humanoid and humanoid.Health <= 0) then
		resetPosition()
		return
	end
	if clock >= nextFilterRefresh then
		refreshFilter()
		nextFilterRefresh = clock + 1
	end
	if position and (root.Position - position).Magnitude > CONFIG.CatchUpDistance then
		resetPosition()
	end
	if not position then
		if clock < retryAt then
			return
		end
		position = findSpawn(root)
		retryAt = clock + 1
		if not position then
			return
		end
		nextChoice = clock + 0.5
	end

	-- Recheck the floor, including while idle (streaming, removed floors, platforms).
	local floor = groundAt(position, position.Y)
	if not floor or floor.Y - position.Y > CONFIG.MaxStepUp then
		resetPosition()
		retryAt = clock + 1
		return
	end
	position = floor
	if not waypoint and clock >= nextChoice then
		waypoint = chooseWaypoint(root)
		nextChoice = clock + rng:NextNumber(0.6, 1.8)
	end

	local moved = 0
	if waypoint then
		local delta = Vector3.new(waypoint.X - position.X, 0, waypoint.Z - position.Z)
		if delta.Magnitude < 0.5 then
			waypoint = nil
			nextChoice = clock + rng:NextNumber(0.6, 1.8)
		else
			local step = math.min(CONFIG.WalkSpeed * dt, delta.Magnitude)
			local nextGround = groundAt(position + delta.Unit * step, position.Y)
			if nextGround and nextGround.Y - position.Y <= CONFIG.MaxStepUp and clearPath(position, nextGround) then
				position = nextGround
				moved = step
				local targetYaw = math.atan2(-delta.X, -delta.Z)
				local turn = math.atan2(math.sin(targetYaw - yaw), math.cos(targetYaw - yaw))
				yaw += turn * math.min(1, dt * 8)
			else
				waypoint = nil
				nextChoice = clock + 0.5
			end
		end
	end
	pose(dt, moved)
	show(true)
end)

-- Only these newly created client-side objects are ever parented or modified.
model.Parent = Workspace
gui.Parent = playerGui
