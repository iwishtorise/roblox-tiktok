local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local handled = {}

local function jointMap(char)
	local j = {}
	local function find(names)
		for _, n in ipairs(names) do
			local m = char:FindFirstChild(n, true)
			if m and m:IsA("Motor6D") then
				return m
			end
		end
	end
	j.root = find({ "RootJoint", "Root" })
	j.waist = find({ "Waist" })
	j.neck = find({ "Neck" })
	j.lhip = find({ "LeftHip", "Left Hip" })
	j.rhip = find({ "RightHip", "Right Hip" })
	j.lknee = find({ "LeftKnee" })
	j.rknee = find({ "RightKnee" })
	j.lankle = find({ "LeftAnkle" })
	j.rankle = find({ "RightAnkle" })
	j.lshoulder = find({ "LeftShoulder", "Left Shoulder" })
	j.rshoulder = find({ "RightShoulder", "Right Shoulder" })
	j.lelbow = find({ "LeftElbow" })
	j.relbow = find({ "RightElbow" })
	return j
end

local function prepare(char)
	if handled[char] then
		return handled[char]
	end
	local animate = char:FindFirstChild("Animate")
	if animate and animate:IsA("LocalScript") then
		animate.Disabled = true
	end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if animator then
		for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
			t:Stop()
		end
	end
	local joints = jointMap(char)
	handled[char] = joints
	return joints
end

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local ph = t * math.pi * 4
	local L = math.sin(ph) ^ 3
	local R = -L
	local bounce = math.abs(math.sin(ph))
	local kick = (math.floor(t * 2) % 4 == 3) and 1 or 0

	local targets = {}
	for _, m in ipairs(workspace:GetChildren()) do
		if m:IsA("Model") and m:GetAttribute("TikTokAvatar") then
			table.insert(targets, m)
		end
	end
	if player.Character then
		table.insert(targets, player.Character)
	end

	for _, char in ipairs(targets) do
		local j = prepare(char)
		if j.root then
			j.root.Transform = CFrame.new(0.15 * L, -0.12 * bounce, 0)
				* CFrame.Angles(0, 0.12 * math.sin(ph * 0.5), 0.05 * L)
		end
		if j.waist then
			j.waist.Transform = CFrame.Angles(0.06 * bounce, 0.1 * L, 0.04 * L)
		end
		if j.neck then
			j.neck.Transform = CFrame.Angles(0, -0.1 * L, 0)
		end
		if j.lhip then
			j.lhip.Transform = CFrame.Angles(-0.5 * math.max(0, L) - 0.6 * kick * math.max(0, L), 0, 0.12)
		end
		if j.rhip then
			j.rhip.Transform = CFrame.Angles(-0.5 * math.max(0, R) - 0.6 * kick * math.max(0, R), 0, -0.12)
		end
		if j.lknee then
			j.lknee.Transform = CFrame.Angles(0.7 * math.max(0, L), 0, 0)
		end
		if j.rknee then
			j.rknee.Transform = CFrame.Angles(0.7 * math.max(0, R), 0, 0)
		end
		if j.lankle then
			j.lankle.Transform = CFrame.Angles(-0.3 * math.max(0, L), 0, 0)
		end
		if j.rankle then
			j.rankle.Transform = CFrame.Angles(-0.3 * math.max(0, R), 0, 0)
		end
		if j.lshoulder then
			j.lshoulder.Transform = CFrame.Angles(0.5 * R, 0, -0.35 - 0.25 * math.max(0, R))
		end
		if j.rshoulder then
			j.rshoulder.Transform = CFrame.Angles(0.5 * L, 0, 0.35 + 0.25 * math.max(0, L))
		end
		if j.lelbow then
			j.lelbow.Transform = CFrame.Angles(-0.6 - 0.4 * math.max(0, R), 0, 0)
		end
		if j.relbow then
			j.relbow.Transform = CFrame.Angles(-0.6 - 0.4 * math.max(0, L), 0, 0)
		end
	end

	for char in pairs(handled) do
		if not char.Parent then
			handled[char] = nil
		end
	end
end)

print("[PASSINHO] cliente ativo: passinho do jamal procedural")