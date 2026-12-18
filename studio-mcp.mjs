import { spawn } from 'node:child_process';
import fs from 'node:fs';

const exe = 'C:/Users/Utilizador/AppData/Local/Roblox/Versions/version-8d7a1009c17e4ff8/StudioMCP.exe';
const method = process.argv[2] || 'tools/list';
const raw = process.argv[3];
const params = raw ? JSON.parse(raw.startsWith('@') ? fs.readFileSync(raw.slice(1), 'utf8') : raw) : {};

const child = spawn(exe, [], { stdio: ['pipe', 'pipe', 'pipe'] });
let buf = '';
const pending = new Map();
let nextId = 1;

child.stderr.on('data', d => process.stderr.write('[stderr] ' + d));
child.stdout.on('data', d => {
  buf += d.toString();
  let idx;
  while ((idx = buf.indexOf('\n')) >= 0) {
    const line = buf.slice(0, idx).trim();
    buf = buf.slice(idx + 1);
    if (!line) continue;
    let msg;
    try { msg = JSON.parse(line); } catch { console.log('[non-json]', line); continue; }
    if (msg.id && pending.has(msg.id)) {
      pending.get(msg.id)(msg);
      pending.delete(msg.id);
    }
  }
});

function send(obj) { child.stdin.write(JSON.stringify(obj) + '\n'); }
function request(m, p) {
  return new Promise((resolve, reject) => {
    const id = nextId++;
    pending.set(id, resolve);
    send({ jsonrpc: '2.0', id, method: m, params: p });
    setTimeout(() => { if (pending.has(id)) { pending.delete(id); reject(new Error('timeout: ' + m)); } }, 30000);
  });
}

try {
  const init = await request('initialize', {
    protocolVersion: '2024-11-05',
    capabilities: {},
    clientInfo: { name: 'qoder-bridge', version: '1.0.0' }
  });
  console.log('[init]', JSON.stringify(init.result?.serverInfo ?? init));
  send({ jsonrpc: '2.0', method: 'notifications/initialized' });
  await new Promise(r => setTimeout(r, Number(process.env.MCP_WAIT || 0)));
  const res = await request(method, params);
  console.log(JSON.stringify(res, null, 2));
} catch (e) {
  console.error('ERROR:', e.message);
} finally {
  child.kill();
  process.exit(0);
}