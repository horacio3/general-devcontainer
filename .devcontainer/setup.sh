#!/bin/bash
set -e

echo "📦 Starting DevContainer Setup..."

# Install Nerd Fonts (app-specific)
echo "📦 Installing Nerd Fonts..."
sudo mkdir -p /usr/local/share/fonts/nerd-fonts
sudo wget -q -O /tmp/FiraCode.zip https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/FiraCode.zip
sudo unzip -q /tmp/FiraCode.zip -d /usr/local/share/fonts/nerd-fonts/
sudo rm /tmp/FiraCode.zip
sudo fc-cache -fv >/dev/null 2>&1

# Install fzf for fuzzy finder
echo "🔍 Installing fzf..."
sudo apt-get update -qq && sudo apt-get install -y fzf

# PowerLevel10k Theme (app-specific customization)
echo "🎨 Installing PowerLevel10k Theme..."
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k 2>/dev/null || true
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions 2>/dev/null || true

# Fix permissions for gitstatus
echo "🔧 Fixing cache permissions..."
sudo mkdir -p /home/node/.cache
sudo chown -R node:node /home/node/.cache
sudo chmod -R 755 /home/node/.cache

# Project-specific zsh config
echo "🎨 Configuring Zsh Theme..."
if [ -f "${PWD}/.devcontainer/zshrc.minimal" ]; then
    cp "${PWD}/.devcontainer/zshrc.minimal" ~/.zshrc
fi
if [ -f "${PWD}/.devcontainer/p10k.lookandfeel.zsh" ]; then
    cp "${PWD}/.devcontainer/p10k.lookandfeel.zsh" ~/.p10k.zsh
fi

# Claude CLI and MCP servers (app-specific)
echo "🤖 Installing Claude CLI..."
npm install -g @anthropic-ai/claude-code@latest
pip install uv

# Create Claude config directory with proper permissions
echo "🔧 Setting up Claude config directory..."
sudo mkdir -p /home/node/.claude
sudo chown -R node:node /home/node/.claude
sudo chmod -R 755 /home/node/.claude

# Install Playwright
echo "🤖 Installing Playwright..."
sudo npm install @playwright/test
sudo npx --yes playwright install
sudo npx playwright install-deps
sudo npx playwright install chromium

# Create symlink for Playwright (it expects Chrome at specific path)
sudo mkdir -p /opt/google/chrome
sudo ln -sf /usr/bin/chromium /opt/google/chrome/chrome

echo "✅ DevContainer setup completed successfully!"