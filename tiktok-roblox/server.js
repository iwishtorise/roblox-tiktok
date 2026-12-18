const express = require('express');
const { WebcastPushConnection } = require('tiktok-live-connector');

const PORT = 3000;
const TIKTOK_USERNAME = 'fabiof298';

const app = express();
let eventQueue = [];

const live = new WebcastPushConnection(TIKTOK_USERNAME);

function connect() {
  live.connect()
    .then(s => console.log('[TIKTOK] Ligado à sala', s.roomId))
    .catch(err => {
      console.error('[TIKTOK] Falha:', err.message, '- nova tentativa em 10s');
      setTimeout(connect, 10000);
    });
}

live.on('chat', data => {
  const words = data.comment.trim().split(/\s+/);
  if (words.length > 2) return;

  const isGiant = words.some(w => w.toLowerCase() === 'rosa');
  const rest = words.filter(w => w.toLowerCase() !== 'rosa');
  if (rest.length !== 1) return;

  const name = rest[0].replace(/^@/, '');
  if (!/^[A-Za-z0-9_]{3,20}$/.test(name)) return;

  console.log(`[CHAT] ${data.uniqueId}: ${data.comment} -> ${name} | rosa: ${isGiant}`);
  if (eventQueue.length < 50) eventQueue.push({ username: name, isGiant });
});

live.on('disconnected', () => {
  console.log('[TIKTOK] Desligado, a reconectar...');
  setTimeout(connect, 5000);
});
live.on('streamEnd', () => console.log('[TIKTOK] Live terminou'));

app.get('/get-events', (req, res) => {
  res.json(eventQueue);
  eventQueue = [];
});

app.listen(PORT, '127.0.0.1', () => {
  console.log(`[SERVIDOR] http://127.0.0.1:${PORT}`);
  connect();
});
