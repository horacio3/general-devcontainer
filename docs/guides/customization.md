# DevContainer Customization Guide

How to customize the agent devcontainer for your specific development needs.

## Adding Development Tools

### Package Installation
Add tools to `.devcontainer/setup.sh`:

```bash
# Install additional CLI tools
sudo apt-get update && sudo apt-get install -y \
    jq \
    tree \
    htop

# Install global npm packages
npm install -g @angular/cli create-react-app

# Install Python packages
pip install requests pandas numpy
```

### VS Code Extensions
Add extensions to `devcontainer.json`:

```json
{
  "customizations": {
    "vscode": {
      "extensions": [
        "existing.extensions",
        "rust-lang.rust-analyzer",
        "golang.go",
        "ms-python.flake8"
      ]
    }
  }
}
```

## Environment Configuration

### Adding Environment Variables
In `devcontainer.json`, add to `remoteEnv` or `containerEnv`:

```json
{
  "remoteEnv": {
    "MY_API_KEY": "${localEnv:MY_API_KEY}",
    "NODE_ENV": "development"
  },
  "containerEnv": {
    "DEBUG": "true",
    "LOG_LEVEL": "debug"
  }
}
```

### Custom Dotfiles
Create `.devcontainer/dotfiles/` directory:

```bash
.devcontainer/dotfiles/
├── .gitconfig
├── .zshrc_custom
└── .vimrc
```

Add to setup script:
```bash
# Copy custom dotfiles
if [ -d ".devcontainer/dotfiles" ]; then
    cp .devcontainer/dotfiles/.* ~/
fi
```

## Port Configuration

### Adding Ports
Update `forwardPorts` in `devcontainer.json`:

```json
{
  "forwardPorts": [3000, 8080, 9000],
  "portsAttributes": {
    "3000": {
      "label": "Frontend Dev Server",
      "onAutoForward": "notify"
    }
  }
}
```

## Volume Mounts

### Adding Persistent Storage
Add custom volumes to `mounts`:

```json
{
  "mounts": [
    "source=my-project-cache,target=/home/node/.cache/my-tool,type=volume",
    "source=${localWorkspaceFolder}/config,target=/home/node/.config,type=bind"
  ]
}
```

## Language-Specific Setup

### Go Development
```bash
# In setup.sh
go install golang.org/x/tools/gopls@latest
go install github.com/air-verse/air@latest
```

### Rust Development
```bash
# In setup.sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source ~/.cargo/env
```

### Java Development
```json
// In devcontainer.json features
"ghcr.io/devcontainers/features/java:1": {
  "version": "17",
  "installMaven": true,
  "installGradle": true
}
```

## Database Integration

### PostgreSQL
```json
// Add to features
"ghcr.io/devcontainers/features/postgres:1": {
  "version": "15"
}
```

### Redis
```bash
# In setup.sh
sudo apt-get install -y redis-server
sudo systemctl enable redis-server
```

## AI Tool Configuration

### Claude Configuration
Create custom rules in `ai/rules/`:

```bash
mkdir -p ai/rules/my-project
echo "# My Project Patterns" > ai/rules/my-project/essentials.md
```

### Custom MCP Servers
Update `.mcp.json`:

```json
{
  "mcpServers": {
    "my-server": {
      "command": "node",
      "args": ["path/to/my-server.js"]
    }
  }
}
```

## Common Customizations

### Shell Configuration
```bash
# Add to setup.sh
echo 'alias ll="ls -la"' >> ~/.zshrc
echo 'export PATH="$PATH:/custom/bin"' >> ~/.zshrc
```

### Git Configuration
```bash
# In setup.sh
git config --global user.name "${GIT_USER}"
git config --global user.email "${GIT_USER_EMAIL}"
git config --global init.defaultBranch "${DEFAULT_GIT_BRANCH:-main}"
```

### SSH Key Forwarding
Ensure SSH agent forwarding works:

```json
{
  "runArgs": [
    "-v", "${env:SSH_AUTH_SOCK}:/tmp/ssh-agent.sock"
  ],
  "remoteEnv": {
    "SSH_AUTH_SOCK": "/tmp/ssh-agent.sock"
  }
}
```

## Testing Customizations

1. **Rebuild Container**: Use "Dev Containers: Rebuild Container" in VS Code
2. **Test Installation**: Verify tools are available after rebuild
3. **Check Environment**: Confirm environment variables are set
4. **Validate Mounts**: Ensure volumes persist data correctly

## Troubleshooting

### Permission Issues
```bash
# Fix ownership
sudo chown -R node:node /home/node/
```

### Path Issues
```bash
# Check PATH
echo $PATH
which your-tool
```

### Missing Dependencies
```bash
# Update package lists
sudo apt-get update
sudo apt-get install -f
```