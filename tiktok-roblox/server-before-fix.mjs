


import express from 'express';
import * as TLC from 'tiktok-live-connector';

const { TikTokLiveConnection, WebcastEvent, ControlEvent } = TLC;

const PORT = 3000;
const TIKTOK_USERNAME = 'fabiof298';
const SIGN_API_KEY = process.env.EULER_KEY || undefined;
const COOLDOWN_MS = 40000;
const VALID_NAME = /^[A-Za-z0-9_]{3,20}$/;

const app = express();
let eventQueue = [];
const lastSpawn = new Map();

const live = new TikTokLiveConnection(
  TIKTOK_USERNAME,
  {
    ...(SIGN_API_KEY ? { signApiKey: SIGN_API_KEY } : {}),
    enableExtendedGiftInfo: true
  }
);



let reconnectTimer = null;
function scheduleReconnect(ms) {
  if (reconnectTimer) return;
  reconnectTimer = setTimeout(() => { reconnectTimer = null; connect(); }, ms);
}

function connect() {
  live.connect()
    .then(s => console.log('[TIKTOK] Ligado à sala', s?.roomId ?? ''))
    .catch(err => {
      console.error('[TIKTOK] Falha:', String(err.message).slice(0, 200));
      scheduleReconnect(15000);
    });
}

live.on(WebcastEvent.CHAT, data => {
  const comment = (data.content || '').trim();
  const who = data.user?.displayId || data.user?.nickname || '';
  const words = comment.split(/\s+/).filter(Boolean);

  const isGiant = words.some(w => w.toLowerCase() === 'rosa');
  const rest = words.filter(w => w.toLowerCase() !== 'rosa');

  let name = null;
  if (rest.length === 1) {
    const candidate = rest[0].replace(/^@/, '');
    if (VALID_NAME.test(candidate)) name = candidate;
  }
  if (!name) {
    const fallback = who.replace(/[^A-Za-z0-9_]/g, '');
    if (VALID_NAME.test(fallback)) name = fallback;
  }
  if (!name) return;

  const key = name.toLowerCase();
  const now = Date.now();
  if (now - (lastSpawn.get(key) || 0) < COOLDOWN_MS) return;
  lastSpawn.set(key, now);

  console.log(`[CHAT] ${who}: "${comment}" -> ${name} | rosa: ${isGiant}`);
  if (eventQueue.length < 50) eventQueue.push({ username: name, isGiant });
});

if (ControlEvent?.DISCONNECTED) {
  live.on(ControlEvent.DISCONNECTED, () => {
    console.log('[TIKTOK] Desligado, a reconectar...');
    scheduleReconnect(5000);
  });
}

app.get('/get-events', (req, res) => {
  res.json(eventQueue);
  eventQueue = [];
});

app.listen(PORT, '127.0.0.1', () => {
  console.log(`[SERVIDOR] http://127.0.0.1:${PORT}`);
  connect();
});


