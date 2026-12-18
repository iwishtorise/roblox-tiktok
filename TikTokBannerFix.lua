-- Reduz o banner TikTok e coloca-o no fundo do palco (lado +Z, oposto a camara).
local BANNER_SCALE = 0.5
local BACK_Z = 33

local function fixBanner()
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("TextLabel") then
			local text = d.Text:upper()
			if text:find("DANCE CHALLENGE") or text:find("TIKTOK LIVE") then
				local root = d:FindFirstAncestorWhichIsA("BasePart")
				while root and root.Parent ~= workspace do
					root = root.Parent
				end
				if not root or root:GetAttribute("BannerFixed") then
					return
				end

				if root:IsA("Model") then
					pcall(function()
						root:ScaleTo(BANNER_SCALE)
					end)
				else
					root.Size = root.Size * BANNER_SCALE
				end

				local pivot = root:GetPivot()
				root:PivotTo(
					CFrame.new(0, pivot.Position.Y, BACK_Z)
						* (pivot - pivot.Position)
				)
				root:SetAttribute("BannerFixed", true)
				print("[BANNER] reduzido e movido para o fundo do palco")
				return
			end
		end
	end
	warn("[BANNER] nao encontrei o banner pelo texto")
end

fixBanner()