@echo off
rem Arranca o servidor TikTok + tunnel. O URL publico aparece na janela "Tunnel".
rem Copia esse URL para a linha ServerURL do script TikTokSpawner no Roblox Studio.
cd /d "%~dp0"
start "TikTok Server" cmd /k "node tiktok-roblox\server.mjs"
start "Tunnel" cmd /k "cloudflared.exe tunnel --url http://127.0.0.1:3000 --no-autoupdate"
echo.
echo Servidor e tunnel a arrancar...
echo O URL publico (trycloudflare.com) aparece na janela "Tunnel".
echo.
pause