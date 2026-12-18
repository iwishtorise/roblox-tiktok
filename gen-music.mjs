import fs from 'fs';
const music = fs.readFileSync('brainrot-music.lua', 'utf8');
const code = `local SSS = game:GetService("ServerScriptService")
local old = SSS:FindFirstChild("BrainrotMusic")
if old then old:Destroy() end
for _, s in ipairs(game:GetService("SoundService"):GetChildren()) do
  if s:IsA("Sound") and string.find(s.Name, "BrainrotTrack") then s:Destroy() end
end
local s = Instance.new("Script")
s.Name = "BrainrotMusic"
s.Source = [==[
${music}
]==]
s.Parent = SSS
return "music v4 installed"`;
fs.writeFileSync('music-server-call.json', JSON.stringify({ name: 'execute_luau', arguments: { studio_id: '7cea2893-6d24-4d60-93d8-d711dd1674c3', datamodel_type: 'Server', code, timeout: 30 } }));
console.log('written');
