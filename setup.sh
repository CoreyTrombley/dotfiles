#!/bin/bash

# ========================================================================
# macOS Development Environment Setup Script
# ========================================================================
# This script installs and configures a complete development environment on macOS
# including common tools, applications, and configurations.
# ========================================================================

# Set up colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Set TOOLS_DIR for scripts and configuration files
TOOLS_DIR="$HOME/tools"
SCRIPTS_DIR="$TOOLS_DIR/scripts"
CONFIG_DIR="$TOOLS_DIR/config"

# Create directory structure
mkdir -p "$SCRIPTS_DIR" "$CONFIG_DIR"

# Function to display section headers
section() {
  echo -e "\n${BLUE}===================================================${NC}"
  echo -e "${BLUE}   $1${NC}"
  echo -e "${BLUE}===================================================${NC}"
}

# Function to check if a command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Function to check if an application exists
app_exists() {
  [ -d "/Applications/$1.app" ] || [ -d "$HOME/Applications/$1.app" ]
}

# Function to check if a cask is installed via Homebrew
cask_installed() {
  brew list --cask "$1" &>/dev/null
}

# ========================================================================
# Check for macOS
# ========================================================================
section "Checking System Requirements"

if [[ "$(uname)" != "Darwin" ]]; then
  echo -e "${RED}This script is designed for macOS only.${NC}"
  exit 1
fi

echo -e "${GREEN}✓ Running on macOS${NC}"

# ========================================================================
# Install Homebrew
# ========================================================================
section "Installing Homebrew"

if command_exists brew; then
  echo -e "${GREEN}✓ Homebrew is already installed${NC}"
  echo -e "${YELLOW}Updating Homebrew...${NC}"
  brew update
else
  echo -e "${YELLOW}Installing Homebrew...${NC}"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install.sh)"
  
  # Add Homebrew to PATH for the current session if it's not already there
  if ! command_exists brew; then
    if [[ -f /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -f /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi
  
  echo -e "${GREEN}✓ Homebrew installed successfully${NC}"
fi

# ========================================================================
# Install Git
# ========================================================================
section "Installing Git"

# Check if git is installed via Homebrew
if brew list git &>/dev/null; then
  CURRENT_GIT_VERSION=$(git --version | awk '{print $3}')
  echo -e "${GREEN}✓ Git is already installed via Homebrew (version $CURRENT_GIT_VERSION)${NC}"
  
  # Update Git to the latest version
  echo -e "${YELLOW}Updating Git to the latest version...${NC}"
  brew upgrade git
else
  # Git might be installed but not via Homebrew
  if command_exists git; then
    SYSTEM_GIT_VERSION=$(git --version | awk '{print $3}')
    echo -e "${YELLOW}System Git detected (version $SYSTEM_GIT_VERSION)${NC}"
    echo -e "${YELLOW}Installing Git via Homebrew to get the latest version...${NC}"
  else
    echo -e "${YELLOW}Installing Git via Homebrew...${NC}"
  fi
  
  # Install Git via Homebrew
  brew install git
  
  # Ensure Homebrew Git takes precedence in PATH
  echo -e "${YELLOW}Ensuring Homebrew Git is used instead of system Git...${NC}"
  if [[ "$(which git)" != *"brew"* ]]; then
    echo -e "${YELLOW}You may need to restart your terminal or add Homebrew to your PATH${NC}"
    echo -e "${YELLOW}Recommended: Add 'export PATH=\"/opt/homebrew/bin:/usr/local/bin:\$PATH\"' to your shell config${NC}"
  fi
  
  # Get the new Git version
  HOMEBREW_GIT_VERSION=$(/opt/homebrew/bin/git --version 2>/dev/null || /usr/local/bin/git --version 2>/dev/null | awk '{print $3}')
  echo -e "${GREEN}✓ Git installed successfully via Homebrew (version $HOMEBREW_GIT_VERSION)${NC}"
fi

# ========================================================================
# Install ZSH and Oh-My-Zsh
# ========================================================================
section "Installing ZSH and Oh-My-Zsh"

# Install ZSH if not already installed
if command_exists zsh; then
  echo -e "${GREEN}✓ ZSH is already installed${NC}"
else
  echo -e "${YELLOW}Installing ZSH...${NC}"
  brew install zsh
  echo -e "${GREEN}✓ ZSH installed successfully${NC}"
fi

# Check if Oh-My-Zsh is installed
if [ -d "$HOME/.oh-my-zsh" ]; then
  echo -e "${GREEN}✓ Oh-My-Zsh is already installed${NC}"
else
  echo -e "${YELLOW}Installing Oh-My-Zsh...${NC}"
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  echo -e "${GREEN}✓ Oh-My-Zsh installed successfully${NC}"
fi

# Make sure ZSH is the default shell
if [[ "$SHELL" != *"zsh"* ]]; then
  echo -e "${YELLOW}Setting ZSH as the default shell...${NC}"
  chsh -s "$(which zsh)"
  echo -e "${GREEN}✓ ZSH set as default shell (will take effect after restart)${NC}"
else
  echo -e "${GREEN}✓ ZSH is already the default shell${NC}"
fi

# ========================================================================
# Install iTerm2
# ========================================================================
section "Installing iTerm2"

if app_exists "iTerm"; then
  echo -e "${GREEN}✓ iTerm2 is already installed${NC}"
else
  echo -e "${YELLOW}Installing iTerm2...${NC}"
  brew install --cask iterm2
  echo -e "${GREEN}✓ iTerm2 installed successfully${NC}"
fi

# ========================================================================
# Install Google Chrome
# ========================================================================
section "Installing Google Chrome"

if app_exists "Google Chrome"; then
  echo -e "${GREEN}✓ Google Chrome is already installed${NC}"
else
  echo -e "${YELLOW}Installing Google Chrome...${NC}"
  brew install --cask google-chrome
  echo -e "${GREEN}✓ Google Chrome installed successfully${NC}"
fi

# ========================================================================
# Install 1Password
# ========================================================================
section "Installing 1Password"

if app_exists "1Password"; then
  echo -e "${GREEN}✓ 1Password is already installed${NC}"
else
  echo -e "${YELLOW}Installing 1Password...${NC}"
  brew install --cask 1password
  echo -e "${GREEN}✓ 1Password installed successfully${NC}"
fi

# ========================================================================
# Install Spotify
# ========================================================================
section "Installing Spotify"

if app_exists "Spotify"; then
  echo -e "${GREEN}✓ Spotify is already installed${NC}"
else
  echo -e "${YELLOW}Installing Spotify...${NC}"
  brew install --cask spotify
  echo -e "${GREEN}✓ Spotify installed successfully${NC}"
fi

# ========================================================================
# Install Claude Desktop and Claude Code
# ========================================================================
section "Installing Claude Applications"

# Claude Desktop
if app_exists "Claude"; then
  echo -e "${GREEN}✓ Claude Desktop is already installed${NC}"
else
  echo -e "${YELLOW}Installing Claude Desktop...${NC}"
  brew install --cask claude
  echo -e "${GREEN}✓ Claude Desktop installed successfully${NC}"
fi

# Claude Code (check if available)
if app_exists "Claude Code" || command_exists "claude-code"; then
  echo -e "${GREEN}✓ Claude Code is already installed${NC}"
else
  echo -e "${YELLOW}Attempting to install Claude Code...${NC}"
  
  # Try to install from Homebrew first
  if brew install --cask claude-code 2>/dev/null; then
    echo -e "${GREEN}✓ Claude Code installed successfully${NC}"
  else
    echo -e "${YELLOW}Claude Code not found in Homebrew.${NC}"
    echo -e "${YELLOW}Please visit Anthropic's website to download Claude Code:${NC}"
    echo -e "${YELLOW}https://www.anthropic.com/claude-code${NC}"
  fi
fi

# ========================================================================
# Install Cursor IDE
# ========================================================================
section "Installing Cursor IDE"

if app_exists "Cursor"; then
  echo -e "${GREEN}✓ Cursor IDE is already installed${NC}"
else
  echo -e "${YELLOW}Installing Cursor IDE...${NC}"
  brew install --cask cursor
  echo -e "${GREEN}✓ Cursor IDE installed successfully${NC}"
fi

# ========================================================================
# Install SizeUp
# ========================================================================
section "Installing SizeUp"

if app_exists "SizeUp"; then
  echo -e "${GREEN}✓ SizeUp is already installed${NC}"
else
  echo -e "${YELLOW}Installing SizeUp...${NC}"
  brew install --cask sizeup
  echo -e "${GREEN}✓ SizeUp installed successfully${NC}"
fi

# ========================================================================
# Install NVM (Node Version Manager)
# ========================================================================
section "Installing NVM"

if [ -d "$HOME/.nvm" ]; then
  echo -e "${GREEN}✓ NVM is already installed${NC}"
else
  echo -e "${YELLOW}Installing NVM...${NC}"
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
  
  # Setup NVM in the current shell
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  
  # Install latest LTS version of Node.js
  echo -e "${YELLOW}Installing latest LTS version of Node.js...${NC}"
  nvm install --lts
  
  echo -e "${GREEN}✓ NVM and Node.js installed successfully${NC}"
fi

# ========================================================================
# Install Docker
# ========================================================================
section "Installing Docker"

if command_exists docker && command_exists docker-compose; then
  echo -e "${GREEN}✓ Docker is already installed${NC}"
else
  echo -e "${YELLOW}Installing Docker...${NC}"
  brew install --cask docker
  echo -e "${GREEN}✓ Docker installed successfully${NC}"
  echo -e "${YELLOW}Please launch Docker.app to complete the installation${NC}"
fi

# ========================================================================
# Install spf13-vim
# ========================================================================
section "Installing spf13-vim"

if [ -f "$HOME/.vimrc.bundles" ] && [ -d "$HOME/.spf13-vim-3" ]; then
  echo -e "${GREEN}✓ spf13-vim is already installed${NC}"
else
  echo -e "${YELLOW}Installing spf13-vim...${NC}"
  curl -L https://bit.ly/spf13-vim3 -o spf13-vim.sh && sh spf13-vim.sh
  rm -f spf13-vim.sh
  echo -e "${GREEN}✓ spf13-vim installed successfully${NC}"
fi

# ========================================================================
# Install github-keys script
# ========================================================================
section "Installing github-keys script"

if [ -f "$SCRIPTS_DIR/github-keys" ]; then
  echo -e "${GREEN}✓ github-keys script is already installed${NC}"
else
  echo -e "${YELLOW}Installing github-keys script...${NC}"
  
  # Create the github-keys script
  cat > "$SCRIPTS_DIR/github-keys" << 'ENDOFSCRIPT'
#!/bin/zsh

# SSH and GPG Key Management Script
# This script checks for existing SSH and GPG keys, creates them if they don't exist,
# and installs any missing dependencies.

set -e  # Exit immediately if a command exits with a non-zero status

# Define colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to check if a command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Function to install dependencies based on OS
install_dependencies() {
  echo -e "${YELLOW}Installing required dependencies...${NC}"
  
  if command_exists apt-get; then
    # Debian/Ubuntu
    sudo apt-get update
    sudo apt-get install -y openssh-client gnupg2
  elif command_exists brew; then
    # macOS with Homebrew
    brew install gnupg
  elif command_exists pacman; then
    # Arch Linux
    sudo pacman -Sy openssh gnupg
  elif command_exists dnf; then
    # Fedora
    sudo dnf install -y openssh gnupg2
  elif command_exists yum; then
    # CentOS/RHEL
    sudo yum install -y openssh gnupg2
  else
    echo "Unable to detect package manager. Please install openssh-client and gnupg manually."
    exit 1
  fi
  
  echo -e "${GREEN}Dependencies installed successfully.${NC}"
}

# Check and install dependencies if needed
echo -e "${BLUE}Checking for required dependencies...${NC}"
if ! command_exists ssh-keygen; then
  echo "ssh-keygen not found."
  install_dependencies
fi

if ! command_exists gpg; then
  echo "gpg not found."
  install_dependencies
fi

# SSH Key Management
echo -e "\n${BLUE}=== SSH Key Management ===${NC}"
SSH_DIR="$HOME/.ssh"
SSH_KEY="$SSH_DIR/id_ed25519"

# Check if .ssh directory exists, create if not
if [ ! -d "$SSH_DIR" ]; then
  echo "Creating .ssh directory..."
  mkdir -p "$SSH_DIR"
  chmod 700 "$SSH_DIR"
fi

# Check if SSH key exists
if [ -f "$SSH_KEY" ]; then
  echo -e "${GREEN}SSH key already exists.${NC}"
  echo -e "${YELLOW}Your public SSH key:${NC}"
  cat "${SSH_KEY}.pub"
else
  echo -e "${YELLOW}No SSH key found. Creating a new ed25519 SSH key...${NC}"
  
  # Get user email for SSH key comment
  echo -e "Enter your email address for the SSH key (or press enter to use git config email):"
  read EMAIL
  
  # If email is empty, try to get it from git config
  if [ -z "$EMAIL" ]; then
    if command_exists git; then
      GIT_EMAIL=$(git config --global user.email)
      if [ -n "$GIT_EMAIL" ]; then
        EMAIL=$GIT_EMAIL
        echo "Using email from git config: $EMAIL"
      else
        EMAIL="github-user@example.com"
        echo "No email found in git config. Using default: $EMAIL"
      fi
    else
      EMAIL="github-user@example.com"
      echo "Git not found. Using default email: $EMAIL"
    fi
  fi
  
  # Create the SSH key
  ssh-keygen -t ed25519 -C "$EMAIL" -f "$SSH_KEY" -N ""
  
  echo -e "${GREEN}SSH key created successfully.${NC}"
  echo -e "${YELLOW}Your public SSH key:${NC}"
  cat "${SSH_KEY}.pub"
fi

# GPG Key Management
echo -e "\n${BLUE}=== GPG Key Management ===${NC}"

# Check if GPG keys exist
GPG_KEYS=$(gpg --list-secret-keys --keyid-format LONG 2>/dev/null)

if [ -n "$GPG_KEYS" ]; then
  echo -e "${GREEN}GPG key(s) already exist:${NC}"
  gpg --list-secret-keys --keyid-format LONG
  
  # Extract and display the key ID of the first GPG key
  KEY_ID=$(gpg --list-secret-keys --keyid-format LONG | grep sec | awk '{print $2}' | cut -d'/' -f2 | head -n1)
  if [ -n "$KEY_ID" ]; then
    echo -e "\n${YELLOW}Your GPG public key (ID: $KEY_ID):${NC}"
    gpg --armor --export $KEY_ID
    echo -e "\n${YELLOW}To use this GPG key with git, run:${NC}"
    echo "git config --global user.signingkey $KEY_ID"
    echo "git config --global commit.gpgsign true"
  fi
else
  echo -e "${YELLOW}No GPG keys found. Creating a new GPG key...${NC}"
  
  # Get user details for GPG key
  echo -e "Enter your name for the GPG key (or press enter to use git config name):"
  read NAME
  
  # If name is empty, try to get it from git config
  if [ -z "$NAME" ]; then
    if command_exists git; then
      GIT_NAME=$(git config --global user.name)
      if [ -n "$GIT_NAME" ]; then
        NAME=$GIT_NAME
        echo "Using name from git config: $NAME"
      else
        NAME="GitHub User"
        echo "No name found in git config. Using default: $NAME"
      fi
    else
      NAME="GitHub User"
      echo "Git not found. Using default name: $NAME"
    fi
  fi
  
  echo -e "Enter your email address for the GPG key (or press enter to use git config email):"
  read EMAIL
  
  # If email is empty, try to get it from git config
  if [ -z "$EMAIL" ]; then
    if command_exists git; then
      GIT_EMAIL=$(git config --global user.email)
      if [ -n "$GIT_EMAIL" ]; then
        EMAIL=$GIT_EMAIL
        echo "Using email from git config: $EMAIL"
      else
        EMAIL="github-user@example.com"
        echo "No email found in git config. Using default: $EMAIL"
      fi
    else
      EMAIL="github-user@example.com"
      echo "Git not found. Using default email: $EMAIL"
    fi
  fi
  
  # Create GPG key configuration file
  GPG_CONFIG=$(mktemp)
  cat > "$GPG_CONFIG" << EOF
     %echo Generating a GPG key
     Key-Type: RSA
     Key-Length: 4096
     Subkey-Type: RSA
     Subkey-Length: 4096
     Name-Real: $NAME
     Name-Email: $EMAIL
     Expire-Date: 0
     %no-protection
     %commit
     %echo GPG key generated
EOF
  
  # Generate the GPG key batch
  gpg --batch --generate-key "$GPG_CONFIG"
  rm "$GPG_CONFIG"
  
  # Extract the key ID of the newly created GPG key
  KEY_ID=$(gpg --list-secret-keys --keyid-format LONG | grep sec | awk '{print $2}' | cut -d'/' -f2 | head -n1)
  
  echo -e "${GREEN}GPG key created successfully.${NC}"
  echo -e "${YELLOW}Your GPG public key (ID: $KEY_ID):${NC}"
  gpg --armor --export $KEY_ID
  
  echo -e "\n${YELLOW}To use this GPG key with git, run:${NC}"
  echo "git config --global user.signingkey $KEY_ID"
  echo "git config --global commit.gpgsign true"
fi

# Get key details for summary
SSH_PUB_KEY=""
if [ -f "${SSH_KEY}.pub" ]; then
  SSH_PUB_KEY=$(cat "${SSH_KEY}.pub")
fi

GPG_PUB_KEY=""
GPG_KEY_ID=""
if [ -n "$KEY_ID" ]; then
  GPG_PUB_KEY=$(gpg --armor --export $KEY_ID)
  GPG_KEY_ID=$KEY_ID
fi

# GitHub Instructions
echo -e "\n${BLUE}=== GitHub Setup Instructions ===${NC}"
echo -e "To add these keys to your GitHub account:"
echo -e "1. Go to GitHub → Settings → SSH and GPG keys"
echo -e "2. Click 'New SSH key', add a title, paste your SSH public key, and click 'Add SSH key'"
echo -e "3. Click 'New GPG key', add a title, paste your GPG public key, and click 'Add GPG key'"

# Summary of keys for easy copying
echo -e "\n${BLUE}=== Key Summary (for easy copying) ===${NC}"
echo -e "${YELLOW}Your SSH public key:${NC}"
echo "$SSH_PUB_KEY"

echo -e "\n${YELLOW}Your GPG public key (ID: $GPG_KEY_ID):${NC}"
echo "$GPG_PUB_KEY"

echo -e "\n${GREEN}You're all set! Your keys are ready to be added to GitHub.${NC}"
ENDOFSCRIPT
  
  # Make the script executable
  chmod +x "$SCRIPTS_DIR/github-keys"
  
  echo -e "${GREEN}✓ github-keys script installed successfully${NC}"
fi

# ========================================================================
# Update PATH to include our scripts directory
# ========================================================================
section "Updating PATH"

# Check if the PATH is already set up in .zshrc
if grep -q "export PATH=\"\$HOME/tools/scripts:\$PATH\"" "$HOME/.zshrc"; then
  echo -e "${GREEN}✓ PATH is already set up${NC}"
else
  echo -e "${YELLOW}Adding scripts directory to PATH...${NC}"
  echo 'export PATH="$HOME/tools/scripts:$PATH"' >> "$HOME/.zshrc"
  echo -e "${GREEN}✓ PATH updated successfully${NC}"
fi

# ========================================================================
# Run github-keys script
# ========================================================================
section "Setting up SSH and GPG keys"

echo -e "${YELLOW}Would you like to set up your SSH and GPG keys now? (y/n)${NC}"
read -r setup_keys

if [[ "$setup_keys" =~ ^[Yy]$ ]]; then
  # Source zshrc to ensure PATH is updated
  source "$HOME/.zshrc" 2>/dev/null || true
  
  # Run the github-keys script
  "$SCRIPTS_DIR/github-keys"
else
  echo -e "${YELLOW}Skipping SSH and GPG key setup.${NC}"
  echo -e "${YELLOW}You can run 'github-keys' anytime to set up your keys.${NC}"
fi

# ========================================================================
# Final Instructions
# ========================================================================
section "Setup Complete"

echo -e "${GREEN}✓ Your macOS development environment has been set up successfully!${NC}"
echo -e "\n${YELLOW}What to do next:${NC}"
echo -e "1. Restart your terminal to apply all changes"
echo -e "2. Open iTerm2 instead of Terminal.app for a better experience"
echo -e "3. If you skipped the key setup, run 'github-keys' to set up your SSH and GPG keys"
echo -e "4. For Docker, launch the Docker.app to complete its setup"
echo -e "\n${BLUE}Happy coding!${NC}"
