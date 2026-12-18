import fs from 'node:fs';
const dance = fs.readFileSync('dance-client.lua', 'utf8');
if (dance.includes(']==]')) throw new Error('bracket conflict');
const code = `local player = game:GetService("Players").LocalPlayer
local ps = player:FindFirstChild("PlayerScripts")
for _, n in ipairs({"DanceClient", "DanceClientV2"}) do
  local old = ps and ps:FindFirstChild(n)
  if old then old.Disabled = true end
end
local d = Instance.new("LocalScript")
d.Name = "DanceClientV3"
d.Source = [==[${dance}]==]
d.Parent = ps
return "danceV3 installed"`;
fs.writeFileSync('mcp-call.json', JSON.stringify({
  name: 'execute_luau',
  arguments: {
    studio_id: '7cea2893-6d24-4d60-93d8-d711dd1674c3',
    code,
    datamodel_type: 'Client',
  },
}));
console.log('payload bytes', fs.statSync('mcp-call.json').size);