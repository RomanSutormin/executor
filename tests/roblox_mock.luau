-- Minimal deterministic Roblox test double, NOT the Roblox renderer/replicator.
local Vector3 = {}
local vectorMeta = {}
function Vector3.new(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, vectorMeta)
end
vectorMeta.__index = function(v, key)
	if key == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	elseif key == "Unit" then
		return v / v.Magnitude
	end
	error("Unexpected Vector3 member: " .. key)
end
vectorMeta.__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
vectorMeta.__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
vectorMeta.__mul = function(a, b) return Vector3.new(a.X * b, a.Y * b, a.Z * b) end
vectorMeta.__div = function(a, b) return Vector3.new(a.X / b, a.Y / b, a.Z / b) end

local CFrame = {}
local frameMeta = {}
local function frame(position, matrix)
	return setmetatable({ Position = position, matrix = matrix or { 1, 0, 0, 0, 1, 0, 0, 0, 1 } }, frameMeta)
end
function CFrame.new(x, y, z)
	return frame(type(x) == "table" and x or Vector3.new(x, y, z))
end
function CFrame.Angles(x, y, z)
	local cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)
	return frame(Vector3.new(), {
		cy * cz, -cy * sz, sy,
		cx * sz + sx * sy * cz, cx * cz - sx * sy * sz, -sx * cy,
		sx * sz - cx * sy * cz, sx * cz + cx * sy * sz, cx * cy,
	})
end
frameMeta.__mul = function(a, b)
	local am, bm, matrix, p = a.matrix, b.matrix, {}, b.Position
	for row = 0, 2 do
		for col = 0, 2 do
			matrix[row * 3 + col + 1] = am[row * 3 + 1] * bm[col + 1]
				+ am[row * 3 + 2] * bm[col + 4] + am[row * 3 + 3] * bm[col + 7]
		end
	end
	return frame(a.Position + Vector3.new(
		am[1] * p.X + am[2] * p.Y + am[3] * p.Z,
		am[4] * p.X + am[5] * p.Y + am[6] * p.Z,
		am[7] * p.X + am[8] * p.Y + am[9] * p.Z
	), matrix)
end

local Enum = setmetatable({}, {
	__index = function(self, category)
		local values = setmetatable({}, { __index = function(_, key) return category .. "." .. key end })
		rawset(self, category, values)
		return values
	end,
})
local UDim = { new = function(...) return { ... } end }
local UDim2 = { new = UDim.new, fromOffset = UDim.new }
local Color3 = { fromRGB = UDim.new }
local RaycastParams = { new = function() return {} end }
math.randomseed(42)
local Random = { new = function()
	return { NextNumber = function(_, low, high) return low + (high - low) * math.random() end }
end }

local function signal()
	local event = { connections = {} }
	function event:Connect(callback)
		local connection = { Connected = true, callback = callback }
		function connection:Disconnect() self.Connected = false end
		table.insert(self.connections, connection)
		return connection
	end
	function event:Fire(...)
		for _, connection in ipairs(table.clone(self.connections)) do
			if connection.Connected then connection.callback(...) end
		end
	end
	function event:count()
		local total = 0
		for _, connection in ipairs(self.connections) do
			if connection.Connected then total += 1 end
		end
		return total
	end
	return event
end

local Instance = {}
local methods = {}
local instanceMeta = {}
instanceMeta.__index = function(self, key)
	if methods[key] then return methods[key] end
	if key == "Destroying" or key == "Activated" then
		if not self._signals[key] then self._signals[key] = signal() end
		return self._signals[key]
	end
	if key == "Position" and self._props.CFrame then return self._props.CFrame.Position end
	return self._props[key]
end
instanceMeta.__newindex = function(self, key, value)
	if key == "Parent" then
		local parent = self._props.Parent
		if parent then
			local index = table.find(parent._children, self)
			if index then table.remove(parent._children, index) end
		end
		if value then table.insert(value._children, self) end
	end
	self._props[key] = value
end
function Instance.new(className)
	return setmetatable({
		_props = { ClassName = className, Name = className },
		_children = {}, _attributes = {}, _signals = {},
	}, instanceMeta)
end
function methods:GetChildren() return table.clone(self._children) end
function methods:FindFirstChild(name)
	for _, child in ipairs(self._children) do
		if child.Name == name then return child end
	end
	return nil
end
function methods:FindFirstChildOfClass(class)
	for _, child in ipairs(self._children) do
		if child.ClassName == class then return child end
	end
	return nil
end
function methods:WaitForChild(name) return self:FindFirstChild(name) end
function methods:IsA(class)
	return self.ClassName == class or (class == "BasePart" and (self.ClassName == "Part" or self.ClassName == "WedgePart"))
end
function methods:SetAttribute(key, value) self._attributes[key] = value end
function methods:GetAttribute(key) return self._attributes[key] end
function methods:Destroy()
	if self._destroyed then return end
	-- Deliberately reject reentrant destruction: lifecycle callbacks must skip
	-- the object which is already firing Destroying.
	assert(not self._destroying, "reentrant Destroy on " .. self.Name)
	self._destroying = true
	self.Destroying:Fire()
	for _, child in ipairs(self:GetChildren()) do child:Destroy() end
	for _, event in pairs(self._signals) do
		for _, connection in ipairs(event.connections) do connection:Disconnect() end
	end
	self.Parent = nil
	self._destroyed = true
	self._destroying = false
end

local Workspace = Instance.new("Workspace")
local world = { noGround = false, blocked = false, ceiling = false, raycasts = 0 }
function Workspace:Raycast(origin, direction, params)
	world.raycasts += 1
	assert(params.RespectCanCollide and params.FilterType == Enum.RaycastFilterType.Exclude, "unsafe raycast filter")
	assert(#params.FilterDescendantsInstances >= 2, "characters/model must be excluded")
	local horizontal = math.sqrt(direction.X ^ 2 + direction.Z ^ 2)
	if (world.blocked and horizontal > 0.001) or (world.ceiling and direction.Y > 0) then
		return { Position = origin + direction * 0.5, Normal = Vector3.new(1, 0, 0), Material = Enum.Material.Concrete }
	end
	if not world.noGround and direction.Y < 0 then
		local t = -origin.Y / direction.Y
		if t >= 0 and t <= 1 then
			return { Position = origin + direction * t, Normal = Vector3.new(0, 1, 0), Material = Enum.Material.Concrete }
		end
	end
	return nil
end

local function makeCharacter(x)
	local character = Instance.new("Model")
	character.Name = "TestCharacter"
	character.Parent = Workspace
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Position = Vector3.new(x, 3, 0)
	root.Parent = character
	local humanoid = Instance.new("Humanoid")
	humanoid.Health = 100
	humanoid.Parent = character
	return character, root, humanoid
end
local player = Instance.new("Player")
player.UserId = 123
local playerGui = Instance.new("PlayerGui")
playerGui.Parent = player
local initialCharacter, initialRoot, initialHumanoid = makeCharacter(0)
player.Character = initialCharacter
local otherCharacter, otherRoot = makeCharacter(20)
local Players = { LocalPlayer = player }
function Players:GetPlayers() return { player, { Character = otherCharacter } } end
local RunService = { Heartbeat = signal(), client = true }
function RunService:IsClient() return self.client end
local UserInputService = { InputBegan = signal(), focused = nil }
function UserInputService:GetFocusedTextBox() return self.focused end
local services = { Players = Players, RunService = RunService, UserInputService = UserInputService, Workspace = Workspace }
local game = { GetService = function(_, name) return assert(services[name], "Unexpected service: " .. name) end }
local warnings = {}
local function warn(message) table.insert(warnings, message) end
