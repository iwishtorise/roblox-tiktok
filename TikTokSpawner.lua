local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

-- URL do tunnel cloudflared (muda se reiniciares o tunnel; atualiza aqui)
local ServerURL = "https://enormous-contributing-awarded-spatial.trycloudflare.com/get-events"

local STAY_TIME = 40
local GIANT_SCALE = 1.5
local MAX_AVATARS = 10
local AVATAR_SPACING = 5

-- Ponto inicial da fila. Ajusta START_X e START_Z se necessário.
local START_X = -20
local START_Z = 20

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

local activeAvatars = {}

-- Avatares cujo tempo acabou mas que continuam no palco
-- porque nao ha ninguem na fila (danca infinita).
local eternalAvatars = {}

local function makePart(name, size, position, color, material, shape)
	local part = workspace:FindFirstChild(name)

	if part then
		-- Garante que a plataforma existente também tem colisão.
		if name == "TikTokPlatform" then
			part.CanCollide = true
			part.Anchored = true
		end
		return part
	end

	part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Anchored = true
	part.CanCollide = true
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth

	if shape then
		part.Shape = shape
	end

	part.Parent = workspace
	return part
end

local function createArena()
	makePart(
		"TikTokPlatform",
		Vector3.new(70, 1, 70),
		Vector3.new(0, 0, 0),
		Color3.fromRGB(24, 27, 43),
		Enum.Material.SmoothPlastic
	)

	makePart(
		"TikTokCentralStage",
		Vector3.new(14, 0.5, 14),
		Vector3.new(0, 0.75, 0),
		Color3.fromRGB(42, 35, 75),
		Enum.Material.Neon,
		Enum.PartType.Cylinder
	)

	local neon = Color3.fromRGB(0, 220, 255)

	makePart("TikTokEdgeNorth", Vector3.new(70, 0.25, 0.35),
		Vector3.new(0, 0.65, -34.5), neon, Enum.Material.Neon)

	makePart("TikTokEdgeSouth", Vector3.new(70, 0.25, 0.35),
		Vector3.new(0, 0.65, 34.5), neon, Enum.Material.Neon)

	makePart("TikTokEdgeEast", Vector3.new(0.35, 0.25, 70),
		Vector3.new(34.5, 0.65, 0), neon, Enum.Material.Neon)

	makePart("TikTokEdgeWest", Vector3.new(0.35, 0.25, 70),
		Vector3.new(-34.5, 0.65, 0), neon, Enum.Material.Neon)

	local stage = workspace:FindFirstChild("TikTokCentralStage")
	if stage and not stage:FindFirstChild("StageLight") then
		local light = Instance.new("PointLight")
		light.Name = "StageLight"
		light.Color = Color3.fromRGB(80, 180, 255)
		light.Brightness = 2
		light.Range = 30
		light.Parent = stage
	end

	-- Jogo claro e brilhante (configurado para a stream)
	Lighting.ClockTime = 14
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(128, 128, 128)
	Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
	Lighting.ExposureCompensation = 0.5
end

createArena()

local function reserveSlot()
	local occupied = {}
	for _, entry in pairs(activeAvatars) do
		if entry.slot then
			occupied[entry.slot] = true
		end
	end

	for slot = 1, MAX_AVATARS do
		if not occupied[slot] then
			return slot
		end
	end
	return nil
end

local function getSlotPosition(slot)
	return Vector3.new(
		START_X + (slot - 1) * AVATAR_SPACING,
		0,
		START_Z
	)
end

local function addEffects(character, isGiant)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.WalkSpeed = 0
		humanoid.AutoRotate = false
	end

	local mainColor = isGiant
		and Color3.fromRGB(255, 70, 170)
		or Color3.fromRGB(70, 200, 255)

	local subColor = isGiant
		and Color3.fromRGB(255, 210, 235)
		or Color3.fromRGB(255, 255, 255)

	local root = character:FindFirstChild("HumanoidRootPart")
	if root then
		local particle = Instance.new("ParticleEmitter")
		particle.Name = "TikTokParticles"
		particle.Color = ColorSequence.new(mainColor, subColor)
		particle.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 1.2),
			NumberSequenceKeypoint.new(1, 0),
		})
		particle.Lifetime = NumberRange.new(0.5, 1)
		particle.Rate = isGiant and 35 or 12
		particle.Speed = NumberRange.new(1, 3)
		particle.LightEmission = 0.7
		particle.Parent = root
	end

	local highlight = Instance.new("Highlight")
	highlight.Name = "TikTokHighlight"
	highlight.FillColor = mainColor
	highlight.OutlineColor = Color3.new(1, 1, 1)
	highlight.FillTransparency = isGiant and 0.65 or 0.88
	highlight.OutlineTransparency = 0.15
	highlight.Parent = character
end

local function calculateScale(isGiant, duration)
	local scale = 1
	if duration then
		scale = math.clamp(1 + ((duration - 30) / 30) * 0.5, 1, 2.5)
	end
	if isGiant then
		scale *= GIANT_SCALE
	end
	return scale
end

local function startDance(character, username)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		warn("[DANCA] Humanoid em falta: " .. username)
		return
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local choices = table.clone(danceAnimations)
	for i = #choices, 2, -1 do
		local j = math.random(1, i)
		choices[i], choices[j] = choices[j], choices[i]
	end

	task.spawn(function()
		for _, animationId in ipairs(choices) do
			if not character.Parent then
				return
			end

			local animation = Instance.new("Animation")
			animation.AnimationId = animationId

			local ok, track = pcall(function()
				return animator:LoadAnimation(animation)
			end)
			animation:Destroy()

			if ok and track then
				track.Priority = Enum.AnimationPriority.Action
				track.Looped = true

				local played = pcall(function()
					track:Play(0.2)
				end)

				if played then
					task.wait(1)
					if track.IsPlaying then
						print("[DANCA OK] " .. username .. " | " .. animationId)
						return
					end
				end

				pcall(function()
					track:Stop()
					track:Destroy()
				end)
			end

			warn("[DANCA] Animacao indisponivel: " .. animationId)
		end

		warn("[DANCA] Nenhuma animacao funcionou para " .. username)
	end)
end

local function createNameTag(character, username, isGiant, giftName, scale)
	local head = character:FindFirstChild("Head")
	if not head then
		return
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TikTokNameTag"
	billboard.Size = UDim2.fromOffset(200, 45)
	billboard.StudsOffset = Vector3.new(0, 2.5 + scale, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 200
	billboard.Parent = head

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = username
		.. (isGiant and " | ROSA" or "")
		.. (giftName and " | PRESENTE" or "")
	label.TextColor3 = isGiant
		and Color3.fromRGB(255, 105, 180)
		or Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextStrokeTransparency = 0.25
	label.Parent = billboard
end

local function spawnRealAvatar(username, isGiant, duration, giftName)
	if type(username) ~= "string"
		or #username < 3
		or #username > 20
		or username:find("%s")
		or not username:match("^[A-Za-z0-9_]+$")
	then
		return
	end

	local key = username:lower()
	if activeAvatars[key] then
		return
	end

	local slot = reserveSlot()
	if not slot then
		warn("[ARENA] Todos os lugares estao ocupados.")
		return
	end

	local entry = { pending = true, slot = slot }
	activeAvatars[key] = entry

	task.spawn(function()
		local success, result = pcall(function()
			local userId = Players:GetUserIdFromNameAsync(username)
			local character = Players:CreateHumanoidModelFromUserId(userId)
			if not character then
				error("O Roblox nao devolveu um avatar.")
			end
			return character
		end)

		if not success then
			if activeAvatars[key] == entry then
				activeAvatars[key] = nil
			end
			warn("[AVATAR] Falha para " .. username .. ": " .. tostring(result))
			return
		end

		local character = result
		local scale = calculateScale(isGiant, duration)

		character.Name = username
		character:SetAttribute("TikTokAvatar", true)
		if isGiant then
			character:SetAttribute("GiantGiftCamera", true)
		end

		if scale ~= 1 then
			local scaled, err = pcall(function()
				character:ScaleTo(scale)
			end)
			if not scaled then
				warn("[ESCALA] " .. username .. ": " .. tostring(err))
			end
		end

		-- Posiciona o avatar pela parte inferior da bounding box, sobre o piso.
		local position = getSlotPosition(slot)
		local platform = workspace:FindFirstChild("TikTokPlatform")
		local floorY = platform
			and (platform.Position.Y + platform.Size.Y / 2)
			or 0.5

		character.Parent = workspace

		local pivot = character:GetPivot()
		local boxCFrame, boxSize = character:GetBoundingBox()
		local bottomOffset =
			boxCFrame.Position.Y - boxSize.Y / 2 - pivot.Position.Y
		local targetY = floorY - bottomOffset + 0.1

		character:PivotTo(
			CFrame.new(position.X, targetY, position.Z)
				* CFrame.Angles(0, math.rad(180), 0)
		)

		-- Evita que o avatar herde velocidade residual ao surgir.
		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end

		addEffects(character, isGiant)
		createNameTag(character, username, isGiant, giftName, scale)

		activeAvatars[key] = { model = character, slot = slot }

		-- Um novo avatar chegou: remove qualquer avatar eterno
		-- (o tempo dele ja tinha acabado).
		for eternalKey, eternalChar in pairs(eternalAvatars) do
			if eternalChar and eternalChar ~= character then
				if eternalChar.Parent then
					eternalChar:Destroy()
				end
				eternalAvatars[eternalKey] = nil
				local cur = activeAvatars[eternalKey]
				if cur and cur.model == eternalChar then
					activeAvatars[eternalKey] = nil
				end
			end
		end

		startDance(character, username)
		print("[AVATAR] " .. username .. " entrou no lugar " .. slot)

		local lifetime = tonumber(duration) or STAY_TIME
		lifetime = math.clamp(lifetime, 1, 300)

		task.delay(lifetime, function()
			-- Verifica se ha outros avatares na arena/fila.
			local others = false
			for otherKey, other in pairs(activeAvatars) do
				if otherKey ~= key and other.model and other.model.Parent then
					others = true
					break
				end
			end

			if others then
				if character and character.Parent then
					character:Destroy()
				end
			else
				-- Fila vazia: o ultimo avatar continua a dancar infinitamente,
				-- mantendo o foco no palco.
				eternalAvatars[key] = character
				print("[ARENA] Fila vazia: " .. username .. " continua a dancar infinitamente.")
			end

			local current = activeAvatars[key]
			if current and current.model == character then
				activeAvatars[key] = nil
			end
		end)
	end)
end

-- Polling: mantém a ligação existente ao servidor Node.js.
task.spawn(function()
	while true do
		local ok, err = pcall(function()
			local response = HttpService:GetAsync(ServerURL)
			local data = HttpService:JSONDecode(response)

			if type(data) ~= "table" then
				return
			end

			for _, event in ipairs(data) do
				if event.username then
					spawnRealAvatar(
						event.username,
						event.isGiant,
						event.duration,
						event.giftName
					)
				end
			end
		end)

		if not ok then
			warn("[TIKTOK] Falha no polling: " .. tostring(err))
		end

		task.wait(1)
	end
end)
