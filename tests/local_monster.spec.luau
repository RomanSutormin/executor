local passed = 0
local function check(value, message)
	assert(value, message)
	passed += 1
end
local name = "__LocalRoamingMonster_123"
local function currentModel() return Workspace:FindFirstChild(name) end
local function currentGui() return playerGui:FindFirstChild(name .. "Controls") end
local function tick(frames, dt)
	for _ = 1, frames or 1 do RunService.Heartbeat:Fire(dt or 1 / 30) end
end
local function hidden(model)
	for _, part in ipairs(model:GetChildren()) do
		if part.LocalTransparencyModifier ~= 1 then return false end
	end
	return true
end
local function flatDistance(a, b)
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end
local function torsoPosition(model) return model:FindFirstChild("Torso").CFrame.Position end
local function pressM(processed)
	UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.M }, processed or false)
end
local function connectionsAre(count)
	check(RunService.Heartbeat:count() == count, "unexpected Heartbeat connection count")
	check(UserInputService.InputBegan:count() == count, "unexpected input connection count")
end
local function gone()
	check(not currentModel() and not currentGui(), "owned model/UI leaked after cleanup")
	connectionsAre(0)
end

-- Wrong runtime and missing UI fail without creating anything.
RunService.client = false
launch()
gone()
check(#warnings == 1, "server runtime should explain why it cannot run")
RunService.client = true
Players.LocalPlayer = nil
launch()
gone()
Players.LocalPlayer = player
playerGui.Parent = nil
launch()
gone()
playerGui.Parent = player

launch()
local model, gui = currentModel(), currentGui()
check(model ~= nil and gui ~= nil, "client model/UI were not created")
check(gui.ResetOnSpawn == false, "controls should survive respawn")
connectionsAre(1)
check(hidden(model), "must not flash at the world origin before ground is found")
for _, part in ipairs(model:GetChildren()) do
	check(part:IsA("BasePart"), "unexpected interactive object in cosmetic model")
	check(part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery,
		"cosmetic parts must not affect physics, touches, or queries")
end

tick()
check(not hidden(model), "monster did not appear on valid ground")
local start = torsoPosition(model)
check(flatDistance(start, initialRoot.Position) >= 7 and flatDistance(start, initialRoot.Position) <= 15,
	"monster must spawn near, but not on, the player")
local walked = false
for _ = 1, 240 do
	tick()
	if flatDistance(start, torsoPosition(model)) > 1 then walked = true end
end
check(walked, "monster did not walk")
check(initialRoot.Position.X == 0 and initialHumanoid.Health == 100 and #initialCharacter:GetChildren() == 2,
	"local character was modified")
check(otherRoot.Position.X == 20 and #otherCharacter:GetChildren() == 2, "another player was modified")

-- Processed input and chat typing must not trigger the shortcut.
pressM(true)
check(not hidden(model), "processed game input toggled the monster")
UserInputService.focused = {}
pressM()
check(not hidden(model), "typing in chat toggled the monster")
UserInputService.focused = nil
pressM()
check(hidden(model), "M did not hide the monster")
local raycasts = world.raycasts
tick(20)
check(world.raycasts == raycasts, "disabled monster should not keep probing the world")
local panel = gui:FindFirstChild("Frame")
panel:FindFirstChild("Toggle").Activated:Fire()
tick()
check(not hidden(model), "touch/click toggle did not restore the monster")

-- A stalled frame is clamped rather than allowing a multi-second movement jump.
tick(30)
local beforeStall = torsoPosition(model)
tick(1, 10)
check(flatDistance(beforeStall, torsoPosition(model)) <= 0.501, "long frame caused a movement jump")

-- A wall blocks further movement, including when it appears along an existing route.
world.blocked = true
local beforeWall = torsoPosition(model)
tick(60)
check(flatDistance(beforeWall, torsoPosition(model)) < 0.001, "monster walked through a detected wall")
world.blocked = false

initialHumanoid.Health = 0
tick()
check(hidden(model), "monster should hide while the player is dead")
initialHumanoid.Health = 100
player.Character = nil
tick()
check(hidden(model), "missing character was not handled")
local respawnCharacter, respawnRoot = makeCharacter(100)
player.Character = respawnCharacter
tick()
check(not hidden(model) and flatDistance(torsoPosition(model), respawnRoot.Position) <= 15,
	"monster did not return near the respawned player")
check(currentGui() == gui, "respawn duplicated/replaced controls")
connectionsAre(1)

respawnRoot.Position = Vector3.new(250, 3, 0)
tick()
check(flatDistance(torsoPosition(model), respawnRoot.Position) <= 15, "monster did not catch up after teleport")
world.noGround = true
tick()
check(hidden(model), "missing/streamed-out ground should hide the monster")
local beforeRetry = world.raycasts
tick(10)
check(world.raycasts == beforeRetry, "missing ground retries should be throttled")
world.noGround = false
tick(40)
check(not hidden(model), "monster did not recover when the floor returned")

-- Reject a spawn under a ceiling, then recover when enough room is available.
pressM()
world.ceiling = true
pressM()
tick()
check(hidden(model), "monster spawned through a low ceiling")
world.ceiling = false
tick(40)
check(not hidden(model), "ceiling recovery failed")

-- Re-running removes the old instance AND its callbacks/UI.
launch()
check(model._destroyed and gui._destroyed, "rerun did not destroy the previous copy")
model, gui = currentModel(), currentGui()
check(model ~= nil and gui ~= nil, "rerun did not create the replacement")
connectionsAre(1)
local matching = 0
for _, child in ipairs(Workspace:GetChildren()) do
	if child.Name == name then matching += 1 end
end
check(matching == 1, "rerun left duplicate monsters")
tick()
gui:FindFirstChild("Frame"):FindFirstChild("Close").Activated:Fire()
gone()
tick(10)
gone()

-- External removal of either owned instance also releases everything else.
launch()
currentModel():Destroy()
gone()
launch()
currentGui():Destroy()
gone()

print("PASS: " .. passed .. " checks (mock Roblox API; renderer/replication require Studio testing)")
