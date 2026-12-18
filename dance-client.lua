local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local danceAnimations = {
	"rbxassetid://507771019",
	"rbxassetid://507771955",
	"rbxassetid://507772104",
	"rbxassetid://507776043",
	"rbxassetid://507776720",
	"rbxassetid://507776879",
	"rbxassetid://507777268",
	"rbxassetid://507777451",
	"rbxassetid://507777623",
}

local handled = {}
local dancers = {}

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

local function danceTracks(character, username)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
		pcall(function()
			t:Stop()
		end)
	end

	task.spawn(function()
		for _, id in ipairs(danceAnimations) do
			if not character.Parent then
				return
			end

			local anim = Instance.new("Animation")
			anim.AnimationId = id

			local ok, track = pcall(function()
				return animator:LoadAnimation(anim)
			end)
			anim:Destroy()

			if ok and track then
				track.Priority = Enum.AnimationPriority.Action
				track.Looped = true

				local played = pcall(function()
					track:Play(0.2)
				end)

				if played then
					task.wait(1)
					if track.IsPlaying and track.Length > 0 then
						track.Stopped:Connect(function()
							if character.Parent then
								track:Play(0.2)
							end
						end)
						print("[DANCA CLIENTE] " .. username .. " | " .. id)
						return
					end
				end

				pcall(function()
					track:Stop()
					track:Destroy()
				end)
			end
		end

		warn("[DANCA CLIENTE] nenhuma animacao: " .. username)
	end)
end

local function dance(character)
	if handled[character] then
		return
	end
	handled[character] = true

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		-- Sem Animator local, o Transform procedural nao e sobrescrito.
		local animate = character:FindFirstChild("Animate")
		if animate and animate:IsA("LocalScript") then
			animate.Disabled = true
		end
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animator then
			animator:Destroy()
		end
		-- Os Motor6D chegam ao cliente depois do Model: espera por eles.
		local joints
		for _ = 1, 20 do
			joints = jointMap(character)
			if joints.root or joints.lhip then
				break
			end
			task.wait(0.25)
		end
		if joints.root or joints.lhip then
			dancers[character] = joints
			print("[DANCA CLIENTE] " .. character.Name .. " | passinho R6")
		else
			warn("[DANCA CLIENTE] rig R6 sem joints: " .. character.Name)
		end
	else
		danceTracks(character, character.Name)
	end
end

local function isTarget(m)
	return m:IsA("Model") and m:GetAttribute("TikTokAvatar")
end

workspace.ChildAdded:Connect(function(m)
	if isTarget(m) then
		task.spawn(dance, m)
	end
end)

workspace.ChildRemoved:Connect(function(m)
	dancers[m] = nil
end)

for _, m in ipairs(workspace:GetChildren()) do
	if isTarget(m) then
		task.spawn(dance, m)
	end
end

player.CharacterAdded:Connect(dance)
if player.Character then
	task.spawn(dance, player.Character)
end

-- Passinho do jamal procedural para rigs R6.
RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local ph = t * math.pi * 4
	local L = math.sin(ph) ^ 3
	local R = -L
	local bounce = math.abs(math.sin(ph))
	local kick = (math.floor(t * 2) % 4 == 3) and 1 or 0
	for char, j in pairs(dancers) do
		if not char.Parent then
			dancers[char] = nil
		else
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
	end
end)

print("[DANCA CLIENTE] ativo (R6 passinho + R15 tracks)")