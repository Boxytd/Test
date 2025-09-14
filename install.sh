#!/bin/bash
# --- Poxyo Automated Installer (v6.0 - Definitive Jackett Edition) ---
set -e
echo "--- Installing Poxyo (Jackett Edition) ---"
read -p "Enter your Jackett URL (e.g., http://127.0.0.1:9117): " JACKETT_URL
read -p "Enter your Jackett API Key: " JACKETT_API_KEY
if [ -z "$JACKETT_URL" ] || [ -z "$JACKETT_API_KEY" ]; then echo "❌ FATAL: Jackett URL and API Key are required. Aborting."; exit 1; fi
echo "Creating config.json..."
cat << EOF > config.json
{ "JACKETT_URL": "${JACKETT_URL}", "JACKETT_API_KEY": "${JACKETT_API_KEY}" }
EOF
echo "Updating packages..."
apt-get update -y > /dev/null
apt-get install -y curl apt-utils build-essential > /dev/null
echo "Installing NVM..."
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
echo "Installing Node.js..."
nvm install --lts
nvm use --lts
echo "Installing Cloudflare Tunnel client..."
curl -L --output cloudflared.deb https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-arm64.deb > /dev/null 2>&1
dpkg -i cloudflared.deb > /dev/null
apt-get install -f -y > /dev/null
echo "Installing Node.js packages..."
npm install --no-fund --no-audit
chmod +x start.sh
echo "Running safe cleanup..."
apt-get clean > /dev/null
rm -f cloudflared.deb
nvm cache clear
echo ""; echo "✅ --- Definitive Jackett Edition Installation Complete! --- ✅"; echo "To start the server, run: ./start.sh"; echo ""
