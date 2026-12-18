
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Posicao fixa da camara para a stream (quando nao ha avatares)
local SPECTATOR_CFRAME = CFrame.new(
	4.00807047, 34.4292145, -57.9001083,
	-1, -9.63566345e-05, 0.000390052097,
	-0, 0.970816016, 0.23982577,
	-0.000401777652, 0.23982577, -0.970815837
)

local currentAvatar = nil
local cameraConnection = nil
local targetNumber = 0
local avatarOrder = {}
local giantUntil = 0

-- Esconde o teu boneco apenas no teu ecrã.
local function hidePlayerCharacter(character)
	local function hide(object)
		if object:IsA("BasePart") then
			object.LocalTransparencyModifier = 1
		elseif object:IsA("Decal") then
			object.Transparency = 1
		end
	end

	for _, object in ipairs(character:GetDescendants()) do
		hide(object)
	end

	character.DescendantAdded:Connect(hide)

	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		humanoid.DisplayDistanceType =
			Enum.HumanoidDisplayDistanceType.None
	end
end

if player.Character then
	task.spawn(hidePlayerCharacter, player.Character)
end

player.CharacterAdded:Connect(hidePlayerCharacter)

local function returnToPlayer()
	targetNumber += 1
	currentAvatar = nil

	if cameraConnection then
		cameraConnection:Disconnect()
		cameraConnection = nil
	end

	-- Sem avatares: camara fixa na posicao da stream
	camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = SPECTATOR_CFRAME
	end
end

local function getLatestAvatar()
	-- Primeiro, procura um gigante de presente ainda ativo.
	if os.clock() < giantUntil then
		for i = #avatarOrder, 1, -1 do
			local avatar = avatarOrder[i]
			if avatar and avatar.Parent == workspace
				and avatar:GetAttribute("GiantGiftCamera") == true then
				return avatar
			end
		end
	end

	for i = #avatarOrder, 1, -1 do
		local avatar = avatarOrder[i]
		if avatar and avatar.Parent == workspace
			and avatar:GetAttribute("TikTokAvatar")
			and avatar:FindFirstChild("HumanoidRootPart") then
			return avatar
		end
	end

	return nil
end

local function stopFollowing()
	targetNumber += 1
	currentAvatar = nil

	if cameraConnection then
		cameraConnection:Disconnect()
		cameraConnection = nil
	end
end

local function followAvatar(avatar)
	if not avatar:IsA("Model")
		or not avatar:GetAttribute("TikTokAvatar") then
		return
	end

	-- Nao interfere enquanto o modo voo esta ativo
	if player:GetAttribute("FlyMode") then
		return
	end

	for i = #avatarOrder, 1, -1 do
		if avatarOrder[i] == avatar then
			table.remove(avatarOrder, i)
		end
	end
	table.insert(avatarOrder, avatar)

	local isGiant = avatar:GetAttribute("GiantGiftCamera") == true

	if isGiant then
		giantUntil = os.clock() + 10
	elseif os.clock() < giantUntil then
		return
	end

	targetNumber += 1
	local myNumber = targetNumber

	local root = avatar:WaitForChild("HumanoidRootPart", 10)
	if not root or myNumber ~= targetNumber or not avatar.Parent then
		return
	end

	currentAvatar = avatar
	camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable

	if cameraConnection then
		cameraConnection:Disconnect()
	end

	cameraConnection = RunService.RenderStepped:Connect(function()
		if myNumber ~= targetNumber then
			return
		end

		-- Modo voo ativo: o SpectatorCamera manda na camara
		if player:GetAttribute("FlyMode") then
			return
		end

		if not currentAvatar or not currentAvatar.Parent then
			return
		end

		local targetRoot =
			currentAvatar:FindFirstChild("HumanoidRootPart")
		if not targetRoot then
			return
		end

		local focus = targetRoot.Position + Vector3.new(0, isGiant and 4 or 2.5, 0)
		local cameraPosition =
			targetRoot.Position
			+ targetRoot.CFrame.LookVector * (isGiant and 20 or 14)
			+ Vector3.new(0, isGiant and 14 or 9, 0)

		camera.CFrame = CFrame.lookAt(cameraPosition, focus)
		camera.Focus = CFrame.new(focus)
	end)

	if isGiant then
		task.delay(10, function()
			if myNumber ~= targetNumber then
				return
			end

			giantUntil = 0
			local nextAvatar = getLatestAvatar()

			if nextAvatar and nextAvatar ~= avatar then
				followAvatar(nextAvatar)
			else
				returnToPlayer()
			end
		end)
	end
end

workspace.ChildAdded:Connect(function(object)
	if object:IsA("Model")
		and object:GetAttribute("TikTokAvatar") then
		task.spawn(followAvatar, object)
	end
end)

workspace.ChildRemoved:Connect(function(object)
	for i = #avatarOrder, 1, -1 do
		if avatarOrder[i] == object then
			table.remove(avatarOrder, i)
		end
	end

	if object == currentAvatar then
		if os.clock() < giantUntil then
			return
		end

		local nextAvatar = getLatestAvatar()
		if nextAvatar then
			task.spawn(followAvatar, nextAvatar)
		else
			returnToPlayer()
		end
	end
end)

for _, object in ipairs(workspace:GetChildren()) do
	if object:IsA("Model")
		and object:GetAttribute("TikTokAvatar") then
		task.spawn(followAvatar, object)
	end
end

-- Vigilante: quando o modo voo desliga, retoma o foco no ultimo avatar;
-- sem avatares, mantem a camara fixa na posicao da stream.
task.spawn(function()
	while true do
		if not player:GetAttribute("FlyMode") then
			if not currentAvatar or not currentAvatar.Parent then
				local nextAvatar = getLatestAvatar()
				if nextAvatar then
					followAvatar(nextAvatar)
				else
					local cam = workspace.CurrentCamera
					if cam then
						if cam.CameraType ~= Enum.CameraType.Scriptable then
							cam.CameraType = Enum.CameraType.Scriptable
						end
						if (cam.CFrame.Position - SPECTATOR_CFRAME.Position).Magnitude > 1 then
							cam.CFrame = SPECTATOR_CFRAME
						end
					end
				end
			end
		end
		task.wait(0.5)
	end
end)

print("[CAMARA] AvatarCamera iniciado")
