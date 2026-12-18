import fs from 'node:fs';
const src = fs.readFileSync('spawner-source.lua', 'utf8');
if (src.includes(']==]')) throw new Error('long bracket conflict');
const code = `local SSS = game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
local old = SSS:FindFirstChild("Script")
if old then old:Destroy() end
local pc = SPS and SPS:FindFirstChild("PassinhoClient")
if pc then pc:Destroy() end
local s = Instance.new("Script")
s.Name = "Script"
s.Source = [==[${src}]==]
s.Parent = SSS
return "v8 len=" .. #s.Source .. " passinhoRemoved=" .. tostring(pc ~= nil)`;
fs.writeFileSync('mcp-call.json', JSON.stringify({
  name: 'execute_luau',
  arguments: {
    studio_id: '7cea2893-6d24-4d60-93d8-d711dd1674c3',
    code,
    datamodel_type: 'Edit',
  },
}));
console.log('payload bytes', fs.statSync('mcp-call.json').size);