local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "TikTokWelcome"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local active = {}

local function show(name, isGiant)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0.06 + 0.075 * #active, 0)
	frame.BackgroundColor3 = isGiant
		and Color3.fromRGB(255, 70, 170)
		or Color3.fromRGB(255, 255, 255)
	frame.BorderSizePixel = 0
	frame.Parent = gui
	table.insert(active, frame)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(0, 0, 0)
	stroke.Transparency = 0.85
	stroke.Thickness = 1
	stroke.Parent = frame

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = isGiant
		and Color3.fromRGB(255, 255, 255)
		or Color3.fromRGB(20, 20, 20)
	label.Text = name .. (isGiant and "  entrou GIGANTE!" or "  entrou no palco!")
	label.Parent = frame

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 22)
	pad.PaddingRight = UDim.new(0, 22)
	pad.Parent = frame

	local bounds = TextService:GetTextSize(
		label.Text, 28, label.Font, Vector2.new(900, 40)
	)
	frame.Size = UDim2.fromOffset(bounds.X + 44, 54)

	frame.BackgroundTransparency = 1
	label.TextTransparency = 1
	TweenService:Create(frame, TweenInfo.new(0.25), { BackgroundTransparency = 0.08 }):Play()
	TweenService:Create(label, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()

	task.delay(4, function()
		local t1 = TweenService:Create(frame, TweenInfo.new(0.4), { BackgroundTransparency = 1 })
		TweenService:Create(label, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
		t1:Play()
		t1.Completed:Wait()
		for i, f in ipairs(active) do
			if f == frame then
				table.remove(active, i)
				break
			end
		end
		frame:Destroy()
	end)
end

workspace.ChildAdded:Connect(function(m)
	if m:IsA("Model") and m:GetAttribute("TikTokAvatar") then
		show(m.Name, m:GetAttribute("GiantGiftCamera") == true)
	end
end)

print("[WELCOME] toast ativo")