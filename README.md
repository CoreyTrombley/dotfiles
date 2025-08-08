# Dotfiles & Dev Environment Setup

This repository contains my personal dotfiles and setup scripts for quickly configuring a new development environment on macOS.

## What's Included

This repository includes:

- **Setup script**: Automatically installs and configures essential development tools and applications
- **Dotfiles**: Configuration files for various tools
- **Scripts**: Utility scripts including the `github-keys` tool for SSH/GPG key management

## Applications & Tools Installed

The main setup script installs and configures:

- **Shell**: Zsh with Oh-My-Zsh
- **Terminal**: iTerm2
- **Version Control**: Git (latest version)
- **Package Management**: Homebrew
- **Node.js**: NVM with latest LTS Node.js
- **Containerization**: Docker
- **Text Editor**: Vim with spf13-vim configuration
- **Applications**:
  - Google Chrome
  - Spotify
  - 1Password
  - Claude Desktop
  - Claude Code
  - Cursor IDE
  - SizeUp (window management)
- **Utility Scripts**:
  - github-keys (SSH/GPG key management for GitHub)

## Quick Start

To set up a new machine, run:

### Option 1: One-line install (automatically downloads and runs setup)
```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/CoreyTrombley/dotfiles/master/setup.sh)"
```

### Option 2: Clone and review before running
```bash
git clone https://github.com/CoreyTrombley/dotfiles.git ~/.dotfiles && cd ~/.dotfiles && ./setup.sh
```

## Individual Tools

### GitHub Keys Script

The `github-keys` script creates and manages SSH and GPG keys for GitHub:

```bash
# Run the script
github-keys
```

Features:
- Detects existing SSH and GPG keys
- Creates new keys if none exist
- Installs dependencies if needed
- Displays keys for easy copying to GitHub
- Configures Git to use your GPG key for signing

## Customization

You can customize this setup by:

1. Editing the setup script to add/remove applications
2. Modifying the dotfiles to suit your preferences
3. Adding your own scripts to the `scripts` directory

## Repository Structure

```
dotfiles/
├── setup.sh              # Main setup script
├── scripts/
│   └── github-keys       # SSH/GPG key management script
└── config/
    ├── .zshrc            # Zsh configuration
    ├── .vimrc.local      # Custom Vim settings
    └── .gitconfig        # Git configuration
```

## Maintenance

To keep your environment up to date:

```bash
# Pull the latest changes
cd ~/dotfiles
git pull

# Run the setup script again to install any new tools
./setup.sh
```

## License

This project is available under the MIT License. Feel free to use, modify, and distribute as you see fit.
