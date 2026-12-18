local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")

local ids = {
	"rbxassetid://118832946470523",
	"rbxassetid://137248948744544",
	"rbxassetid://124984738215587",
	"rbxassetid://133664122932845",
	"rbxassetid://140045094283652",
	"rbxassetid://120968328156745",
}

local sounds = {}
for i, id in ipairs(ids) do
	local s = Instance.new("Sound")
	s.Name = "BrainrotTrack" .. i
	s.SoundId = id
	s.Volume = 3
	s.Parent = SoundService
	sounds[i] = s
end

local index = 0
local function playNext()
	index = index % #sounds + 1
	for _, o in ipairs(sounds) do
		if o.IsPlaying then
			o:Stop()
		end
	end
	local s = sounds[index]
	s.TimePosition = 0
	s:Play()
end

for _, s in ipairs(sounds) do
	s.Ended:Connect(function()
		if sounds[index] == s then
			playNext()
		end
	end)
end

task.spawn(function()
	ContentProvider:PreloadAsync(sounds)
	playNext()
	local silent = 0
	while true do
		task.wait(3)
		local s = sounds[index]
		if not s.IsPlaying then
			playNext()
			silent = 0
		elseif s.PlaybackLoudness < 30 then
			silent = silent + 3
			if silent >= 9 then
				playNext()
				silent = 0
			end
		else
			silent = 0
		end
	end
end)