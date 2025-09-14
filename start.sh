#!/bin/bash
cleanup() { echo -e "\n🛑 Shutting down..."; pkill -P $$; rm -rf ~/Poxyo/temp_downloads; rm -f /tmp/addon_tunnel.log /tmp/video_tunnel.log; echo "Cleanup complete."; exit 0; }
trap cleanup INT
echo "🚀 Starting all Poxyo services..."
cd "$(dirname "$0")"
mkdir -p ~/Poxyo/temp_downloads
cloudflared tunnel --url http://localhost:7000 > /tmp/addon_tunnel.log 2>&1 &
cloudflared tunnel --url http://localhost:8888 > /tmp/video_tunnel.log 2>&1 &
echo "Waiting for tunnels..."
sleep 5
ADDON_URL=$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' /tmp/addon_tunnel.log | head -n 1)
VIDEO_URL=$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' /tmp/video_tunnel.log | head -n 1)
if [ -z "$ADDON_URL" ] || [ -z "$VIDEO_URL" ]; then echo "❌ FATAL: Failed to create tunnels."; cleanup; exit 1; fi
echo "✅ Tunnels are live!"; echo ""
export PUBLIC_ADDON_URL=$ADDON_URL
export PUBLIC_VIDEO_URL=$VIDEO_URL
echo "Starting backend server..."
node server.js &
echo "Starting addon server..."
node addon.js
