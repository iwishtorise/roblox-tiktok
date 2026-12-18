# Roblox + TikTok

Projeto de integração TikTok → Roblox (sem `node_modules`, `__MACOSX` nem screenshots).

## Conteúdo principal

- `TikTokSpawner.lua` / `TikTokSpawner.rbxmx` — spawner de eventos TikTok no Roblox.
- `TikTokBannerFix.lua` / `TikTokBannerFix.rbxmx` — correção do banner TikTok.
- `dance-client.lua`, `passinho-client.lua`, `stagefx-v2.lua`, `brainrot-music.lua`, `avcam-v2.lua`, `welcome-toast.lua` — scripts de cliente/efeitos/emotes/música.
- `tiktok-roblox/` — servidor Node.js (`server.mjs`, `server.js`, `package.json`) que liga o TikTok ao Roblox Studio.
- `iniciar-tiktok.bat`, `*.ps1`, `*.mjs` — arranque e deploy.
- `*.json` (`mcp-*`, `*-call.json`) — payloads de chamadas MCP/Studio.

## Excluído do Git (ver `.gitignore`)

- `cloudflared.exe` (52,8 MB — binário grande, não versionar)
- `tiktok-page.html` (página TikTok guardada com identificadores `webId` / `encryptedWebid`)
- `*.log` (logs de túnel/servidor)
- `screen*.png`, `crop-*.png` (screenshots de desenvolvimento — removidos do repo)
- `node_modules/`, `__MACOSX/`, `.DS_Store`

## Como executar

```bash
cd tiktok-roblox
npm install
node server.mjs
```

O servidor lê a chave de assinatura de `process.env.EULER_KEY` (não há chaves no código).
