local RunService = game:GetService("RunService")

local tiles, spots, strips, lasers, laserLocals = {}, {}, {}, {}, {}
local hub, ball, ballLight, strobe

for _, d in ipairs(workspace:GetDescendants()) do
	local n = d.Name
	if d:IsA("BasePart") then
		if n:match("^TikTokFloorTile_") then
			table.insert(tiles, d)
		elseif n:match("^TikTokSpotHead%d+$") then
			local sp = d:FindFirstChildOfClass("SpotLight")
			local bm = d:FindFirstChild("TikTokBeam")
			if sp then
				sp.Range = 60
				sp.Angle = 32
				sp.Shadows = true
				if bm then bm.Transparency = 0.85 end
				table.insert(spots, { head = d, spot = sp, beam = bm, len = bm and bm.Size.Y or 35 })
			end
		elseif n:match("^TikTokWallStrip") or n == "TikTokWallTop" or n == "TikTokCeilingGlow" then
			table.insert(strips, d)
		elseif n:match("^TikTokLaser%d+$") then
			d.Transparency = 0.85
			table.insert(lasers, d)
		elseif n == "TikTokLaserHub" then
			hub = d
		elseif n == "TikTokDiscoBall" then
			ball = d
			ballLight = d:FindFirstChildOfClass("PointLight")
		elseif n == "TikTokStrobeAnchor" then
			strobe = d:FindFirstChildOfClass("PointLight")
		end
	end
end

if hub then
	for _, l in ipairs(lasers) do
		table.insert(laserLocals, hub.CFrame:ToObjectSpace(l.CFrame))
	end
end

local t0 = os.clock()
RunService.Heartbeat:Connect(function()
	local t = os.clock() - t0
	for i, tile in ipairs(tiles) do
		tile.Color = Color3.fromHSV((t * 0.12 + i * 0.04) % 1, 0.9, 1)
	end
	for i, s in ipairs(spots) do
		local a = t * 1.6 + i * math.pi / 3.5
		local target = Vector3.new(math.cos(a) * 16, 0, 12 + math.sin(a) * 10)
		local cf = CFrame.lookAt(s.head.Position, target) * CFrame.Angles(math.rad(90), 0, 0)
		s.head.CFrame = cf
		local c = Color3.fromHSV((t * 0.15 + i * 0.13) % 1, 1, 1)
		s.spot.Color = c
		s.spot.Brightness = (t % 2 < 0.15) and 3.5 or 2.2
		if s.beam then
			s.beam.CFrame = cf * CFrame.new(0, -s.len / 2, 0)
			s.beam.Color = c
		end
	end
	for i, st in ipairs(strips) do
		st.Color = Color3.fromHSV((t * 0.1 + i * 0.07) % 1, 0.85, 1)
	end
	if hub then
		local hc = CFrame.new(0, 21, 0) * CFrame.Angles(0, t * 1.4, 0)
		hub.CFrame = hc
		local c = Color3.fromHSV((t * 0.2) % 1, 1, 1)
		for i, l in ipairs(lasers) do
			l.CFrame = hc * laserLocals[i]
			l.Color = c
		end
	end
	if ball then
		ball.CFrame = CFrame.new(ball.Position) * CFrame.Angles(0, t * 2, 0)
		if ballLight then
			ballLight.Color = Color3.fromHSV((t * 0.25) % 1, 0.7, 1)
			ballLight.Range = 50
			ballLight.Brightness = 1.5
		end
	end
	if strobe then
		strobe.Enabled = (t % 2) < 0.12
	end
end)
print("[FX] Discoteca v2: pools de luz a varrer o chao, " .. #spots .. " spots, " .. #lasers .. " lasers")