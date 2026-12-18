import fs from 'fs';
const src = fs.readFileSync('stagefx-v2.lua', 'utf8');
const code = `local SSS = game:GetService("ServerScriptService")
local old = {}
for _, c in ipairs(SSS:GetChildren()) do
  if c:IsA("Script") and (c.Name == "StageFX" or string.find(c.Source, "Discoteca v2", 1, true)) then old[#old+1] = c end
end
for _, c in ipairs(old) do c:Destroy() end
local s = Instance.new("Script")
s.Name = "StageFX"
s.Source = [==[
${src}
]==]
s.Parent = SSS
local n = 0
for _, d in ipairs(workspace:GetDescendants()) do
  if d:IsA("Highlight") and d.Name == "TikTokHighlight" then d.Enabled = true d.FillTransparency = 0.96 d.OutlineTransparency = 1 n = n + 1 end
end
return "StageFX redeployed, old=" .. #old .. " highlights=" .. n`;
fs.writeFileSync('fx-call.json', JSON.stringify({ name: 'execute_luau', arguments: { studio_id: '7cea2893-6d24-4d60-93d8-d711dd1674c3', datamodel_type: 'Server', code, timeout: 30 } }));
const music = fs.readFileSync('brainrot-music.lua', 'utf8');
const clientCode = `local sps = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerScripts")
local n = 0
if sps then local o = sps:FindFirstChild("BrainrotMusic") if o then o:Destroy() n = n + 1 end end
for _, s in ipairs(game:GetService("SoundService"):GetChildren()) do
  if s:IsA("Sound") and string.find(s.Name, "BrainrotTrack") then s:Destroy() n = n + 1 end
end
return "client music removed " .. n`;
fs.writeFileSync('music-client-call.json', JSON.stringify({ name: 'execute_luau', arguments: { studio_id: '7cea2893-6d24-4d60-93d8-d711dd1674c3', datamodel_type: 'Client', code: clientCode, timeout: 30 } }));
const serverCode = `local SSS = game:GetService("ServerScriptService")
local old = SSS:FindFirstChild("BrainrotMusic")
if old then old:Destroy() end
local s = Instance.new("Script")
s.Name = "BrainrotMusic"
s.Source = [==[
${music}
]==]
s.Parent = SSS
return "server music installed"`;
fs.writeFileSync('music-server-call.json', JSON.stringify({ name: 'execute_luau', arguments: { studio_id: '7cea2893-6d24-4d60-93d8-d711dd1674c3', datamodel_type: 'Server', code: serverCode, timeout: 30 } }));
console.log('calls written');
