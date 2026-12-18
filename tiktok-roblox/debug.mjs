import * as TLC from 'tiktok-live-connector';
const { TikTokLiveConnection, WebcastEvent } = TLC;

const live = new TikTokLiveConnection('fabiof298', {
  signApiKey: process.env.EULER_KEY
});

let n = 0;
live.on(WebcastEvent.CHAT, data => {
  n++;
  if (n <= 3) {
    console.log('----- CHAT RAW -----');
    console.log(JSON.stringify(data, null, 2));
  }
});

live.connect()
  .then(s => console.log('[TIKTOK] Ligado à sala', s?.roomId ?? ''))
  .catch(err => console.error('[TIKTOK] Falha:', String(err.message).slice(0, 200)));
