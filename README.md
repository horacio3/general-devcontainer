# Agent DevContainer

A development environment for AI agent development using DevContainers with Claude Code, MCP servers, and modern development tools.

## Quick Start

### Prerequisites
- **Docker Desktop** and **VS Code** with [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

### Setup
1. **Clone this repository**
   ```bash
   git clone <repository-url>
   cd agent-devcontainer
   ```

2. **Open in VS Code**
   ```bash
   code .
   ```

3. **Launch DevContainer**
   - VS Code will prompt to "Reopen in Container"
   - Or use Command Palette → "Dev Containers: Reopen in Container"

4. **Wait for automatic setup**
   The container will install and configure all tools automatically.

### Verify Installation
Once the container is running:
```bash
claude --version
aws --version
terraform --version
```

> **Note**: To use AI tools like Claude, you'll need to set up API keys. See [Environment Configuration](#environment-configuration) below.

## Environment Configuration

### Optional Environment Variables
Set these in your local environment to enable specific tools:

#### AI Tools
- `ANTHROPIC_API_KEY` - Required for Claude CLI (get from [Anthropic Console](https://console.anthropic.com/))

#### AWS Services
- `AWS_PROFILE` - AWS profile name for AWS CLI
- `CLAUDE_CODE_USE_BEDROCK` - Use AWS Bedrock instead of Anthropic API

#### Development Settings
- `GIT_USER` - Git username for commits
- `GIT_USER_EMAIL` - Git email for commits
- `DEFAULT_GIT_BRANCH` - Default git branch name

### AWS Configuration (Optional)
Only required if using AWS services:
- AWS credentials at `~/.aws/` (use `aws configure`)
- Appropriate IAM permissions

## Available Tools

The development environment provides these command-line tools:

- **`claude`** - AI-powered development assistance
- **`aws`** - Amazon Web Services CLI
- **`terraform`** / **`terragrunt`** - Infrastructure as Code
- **`node`** / **`npm`** / **`yarn`** - Node.js ecosystem
- **`python`** / **`pip`** / **`uv`** - Python development
- **`playwright`** - Browser automation and testing

## What's Included

### Base Runtime
- **Node.js 24** (JavaScript/TypeScript runtime)
- **Python** (latest stable version)
- **Zsh** with Oh My Zsh framework
- **Debian Bullseye** base OS

### Development Tools
- **AWS CLI** - Cloud services management
- **GitHub CLI** (`gh`) - Git repository management
- **Docker-in-Docker** - Container orchestration
- **Terraform** - Infrastructure as Code (IaC)
- **PowerShell** - Cross-platform automation shell

### AI & Agent Development
- **Claude Code CLI** - AI-powered development assistant
- **MCP Servers** - Model Context Protocol implementation
- **Playwright** - Web browser automation framework
- **uv** - Modern Python package and project manager

### IDE Extensions
Pre-installed VS Code extensions organized by purpose:
- **AI Development**: Claude Code, GitHub Copilot, Amazon Q
- **Cloud Development**: AWS Toolkit, CloudFormation support
- **Python Stack**: Pylance (language server), Ruff (linter/formatter), debugger
- **JavaScript/TypeScript**: ESLint, Prettier, TypeScript support
- **DevOps**: Docker tools, Terraform, YAML support
- **Developer Experience**: GitLens, spell checker, TODO highlighter

### Terminal & UI Enhancements
- **PowerLevel10k** - Feature-rich Zsh theme with git integration
- **Nerd Fonts (FiraCode)** - Programming fonts with icons and ligatures
- **fzf** - Command-line fuzzy finder for file/history search
- **Chromium** - Headless browser engine for testing and automation

## Architecture Overview

```mermaid
graph TB
    subgraph "Host System"
        H1[".env variables<br/>ANTHROPIC_API_KEY<br/>AWS_PROFILE"]
        H2["~/.aws/<br/>credentials & config"]
        H3["VS Code<br/>DevContainer Extension"]
        H4["Docker Desktop"]
    end
    
    subgraph "DevContainer"
        C1["Environment Variables<br/>↓ Inherited from host<br/>ANTHROPIC_API_KEY<br/>AWS_PROFILE"]
        C2["Mounted Volumes<br/>~/.aws → /home/node/.aws<br/>Persistent config storage"]
        C3["Installed Tools<br/>claude CLI, terraform<br/>python, node, playwright"]
        C4["VS Code Server<br/>Extensions & settings"]
    end
    
    subgraph "Application Layer"
        A1["Your Code<br/>/workspaces/project"]
        A2["Runtime Access<br/>process.env.ANTHROPIC_API_KEY<br/>AWS SDK auto-discovery"]
        A3["Tool Access<br/>claude, aws cli<br/>terraform, python"]
    end
    
    H1 --> C1
    H2 --> C2
    H3 --> C4
    H4 --> C3
    
    C1 --> A2
    C2 --> A2
    C3 --> A3
    C4 --> A1
    
    style H1 fill:#e1f5fe
    style H2 fill:#e1f5fe
    style C1 fill:#f3e5f5
    style C2 fill:#f3e5f5
    style A1 fill:#e8f5e8
    style A2 fill:#e8f5e8
```

## Container Configuration

### Persistent Storage
- **Command History** - Shell command history across container restarts
- **Claude Configuration** - AI assistant settings and authentication
- **AWS Credentials** - Direct access to local AWS configuration
- **Tool Cache** - Shared cache for AI tools and dependencies
- **Shared Configuration** - Common AI tool configuration

### Security & Networking
- **Enhanced Capabilities** - NET_ADMIN & NET_RAW for network operations
- **SSH Agent Forwarding** - Secure access to local SSH keys
- **Port Forwarding** - Pre-configured ports: []

### Runtime Configuration
The container automatically configures:
- **Tool Paths** - Claude CLI, AI documentation, and rules directories
- **Protocol Support** - MCP (Model Context Protocol) configuration
- **Cloud Integration** - AWS profile and credentials passthrough
- **Development Context** - Project-specific environment variables

## Getting Started

1. **Clone this repository**
   ```bash
   git clone <repository-url>
   cd agent-devcontainer
   ```

2. **Open in VS Code**
   ```bash
   code .
   ```

3. **Launch DevContainer**
   - VS Code will detect the DevContainer and prompt to "Reopen in Container"
   - Alternatively: Command Palette → "Dev Containers: Reopen in Container"

4. **Automatic Setup**
   The container will automatically execute the setup script to install and configure all tools.

## Troubleshooting

### Common Issues

**Permission denied errors:**
- Setup script handles permissions automatically
- Manual fix: `sudo chown -R node:node /home/node/.claude`

**Missing environment variables:**
- Verify variables are set in your local environment before starting container
- Container inherits environment from host system

**Docker-related problems:**
- Ensure Docker Desktop is running and has sufficient resources
- Check available disk space and memory allocation

## Customization

### Adding Tools
Modify `.devcontainer/setup.sh` to install additional packages or tools during container build.

### IDE Configuration
Update `devcontainer.json` → `customizations.vscode.settings` to customize VS Code behavior.

### Environment Setup
Add environment variables in `devcontainer.json` → `remoteEnv` or `containerEnv` sections.

For detailed customization examples, see the [Customization Guide](docs/guides/customization.md).