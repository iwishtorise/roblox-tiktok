import fs from 'node:fs';
const spawner = fs.readFileSync('spawner-source.lua', 'utf8');
const cam = fs.readFileSync('avcam-v2.lua', 'utf8');
const dance = fs.readFileSync('dance-client.lua', 'utf8');
const welcome = fs.readFileSync('welcome-toast.lua', 'utf8');
const music = fs.readFileSync('brainrot-music.lua', 'utf8');
const stagefx = fs.readFileSync('stagefx-v2.lua', 'utf8');
for (const s of [spawner, cam, dance, welcome, music, stagefx]) if (s.includes(']==]')) throw new Error('bracket conflict');
const code = `local SSS = game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
local L = game:GetService("Lighting")

local old = SSS:FindFirstChild("Script")
if old then old:Destroy() end
local s = Instance.new("Script")
s.Name = "Script"
s.Source = [==[${spawner}]==]
s.Parent = SSS

local oldCam = SPS:FindFirstChild("AvatarCamera")
if oldCam then oldCam:Destroy() end
local c = Instance.new("LocalScript")
c.Name = "AvatarCamera"
c.Source = [==[${cam}]==]
c.Parent = SPS

local oldDance = SPS:FindFirstChild("DanceClient")
if oldDance then oldDance:Destroy() end
local d = Instance.new("LocalScript")
d.Name = "DanceClient"
d.Source = [==[${dance}]==]
d.Parent = SPS

local oldWelcome = SPS:FindFirstChild("WelcomeToast")
if oldWelcome then oldWelcome:Destroy() end
local w = Instance.new("LocalScript")
w.Name = "WelcomeToast"
w.Source = [==[${welcome}]==]
w.Parent = SPS

local oldMusic = SPS:FindFirstChild("BrainrotMusic")
if oldMusic then oldMusic:Destroy() end
local oldMusicS = SSS:FindFirstChild("BrainrotMusic")
if oldMusicS then oldMusicS:Destroy() end
local m = Instance.new("Script")
m.Name = "BrainrotMusic"
m.Source = [==[${music}]==]
m.Parent = SSS

local oldFx = SSS:FindFirstChild("StageFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Script")
fx.Name = "StageFX"
fx.Source = [==[${stagefx}]==]
fx.Parent = SSS

for _, d in ipairs(L:GetChildren()) do
  if d:IsA("BloomEffect") then
    d.Intensity = 0.2
    d.Threshold = 1.6
  end
end

for _, m in ipairs(workspace:GetChildren()) do
  if m:IsA("Model") and m:GetAttribute("TikTokAvatar") then
    m:Destroy()
  end
end

for _, n in ipairs({"TikTokClubCeiling", "TikTokClubWallL", "TikTokClubWallR", "TikTokCeilingGlow"}) do
  local p = workspace:FindFirstChild(n)
  if p then p:Destroy() end
end
L.Brightness = 1.2
L.Ambient = Color3.fromRGB(70, 70, 90)
L.OutdoorAmbient = Color3.fromRGB(45, 45, 65)
L.ExposureCompensation = 0

for _, d in ipairs(workspace:GetDescendants()) do
  if d:IsA("PointLight") and d.Name == "StageLight" then d.Brightness = 0.8 end
  if d:IsA("PointLight") and d.Parent.Name == "TikTokStrobeAnchor" then d.Brightness = 2 end
end

local spots = {{-28, 24}, {0, 24}, {28, 24}, {-28, 8}, {0, 8}, {28, 8}}
for i, pt in ipairs(spots) do
  local anchor = workspace:FindFirstChild("TikTokRowLight" .. i)
  if not anchor then
    anchor = Instance.new("Part")
    anchor.Name = "TikTokRowLight" .. i
    anchor.Size = Vector3.new(1, 1, 1)
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.Transparency = 1
    anchor.Parent = workspace
  end
  anchor.Position = Vector3.new(pt[1], 18, pt[2])
  local pl = anchor:FindFirstChildOfClass("PointLight")
  if not pl then
    pl = Instance.new("PointLight")
    pl.Color = Color3.fromRGB(255, 240, 220)
    pl.Range = 45
    pl.Shadows = false
    pl.Parent = anchor
  end
  pl.Brightness = 0.5
end
return "persist v12: server music, stagefx dim, faint highlights, calm bloom"`;
fs.writeFileSync('mcp-call.json', JSON.stringify({
  name: 'execute_luau',
  arguments: {
    studio_id: '7cea2893-6d24-4d60-93d8-d711dd1674c3',
    code,
    datamodel_type: 'Edit',
  },
}));
console.log('payload bytes', fs.statSync('mcp-call.json').size);