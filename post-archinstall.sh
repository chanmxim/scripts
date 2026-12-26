#!/bin/bash

# Exit if a command exits with non-zero status
set -e

USERNAME=chanmxim
EMAIL=chanmxim@gmail.com
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PACMAN_PKGS=(
    # ---------------------------------------
    # System Core & Networking 
    # ---------------------------------------
    "linux-lts"
    "linux-lts-headers"
    "networkmanager"
    "firewalld"
    "base-devel"
    "curl"
    "wget"
    "unzip"
    "unrar"
    "zram-generator"

    # ---------------------------------------
    # Terminal Utilities
    # ---------------------------------------
    "zsh"
    "zsh-completions"
    "zsh-syntax-highlighting"
    "tmux"
    "stow"
    "wl-clipboard"
    "ripgrep"
    "fd"
    "fzf"
    "bat"
    "less"
    "tree"
    "nmap"

    # ---------------------------------------
    # Other Utilities
    # ---------------------------------------
    "usbutils"
    "xdg-utils"
    "v4l2loopback-dkms"
    "xorg-xhost"
    "hyprpolkitagent"

    # ---------------------------------------
    # Ricing
    # ---------------------------------------
    "starship"
    "fastfetch"
    "ttf-jetbrains-mono-nerd"
    "hyprpaper"
    "rofi"
    "waybar"
    "swaync"

    # ---------------------------------------
    # Version Control & Devops
    # ---------------------------------------
    "git"
    "lazygit"
    "docker"
    "docker-compose"

    # ---------------------------------------
    # Programming Languages & Toolchains 
    # ---------------------------------------
    # C/C++
    "clang"
    "cmake"
    "make"
    "gcc"

    # Javascript
    "nodejs"
    "npm"
    "typescript"
    "typescript-language-server"

    # Python
    "pyright"
    "python"

    # Rust
    "rustup"
    "rust-analyzer"

    # Go
    "go"
    "gopls"

    # Others
    "hugo"
    "bash-language-server" 
    "lua-language-server"
    "vscode-html-languageserver"
    "vscode-css-languageserver"
    "vscode-json-languageserver"
    "typos-lsp"

    # ---------------------------------------
    # Editors
    # ---------------------------------------
    "neovim"
    "yazi"

    # ---------------------------------------
    # GUI Applications 
    # ---------------------------------------
    # jetbrains toolbox (not included in pacman)
    "firefox"
    "kdenlive"
    "gimp"
    "audacity"
    "obs-studio"
    "discord"
    "telegram-desktop"
    "steam"
    "loupe"
    "mpv"
    "timeshift"
    "nwg-look"
    "pavucontrol"
)

AUR_PKGS=(
    "google-chrome"	
)

echo "Starting Arch Linux Post-Install..."

# =============================
# PACMAN PACKAGES & KERNEL
# =============================

echo "Updating system..."
pacman -Syu --noconfirm

echo "Installing official packages..."
pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}"

# Regenerating GRUB configurations to recognize fallback lts kernel 
echo "Regenerating GRUB configurations..."
# grub-mkconfig -o /efi/grub/grub.cfg 

# =============================
# SYSTEM SERVICES & GROUPS
# =============================
# ---------------------------------------
# NOTE: Consider running [sudo nmcli connection modify "WIFI NAME" ipv4.ignore-auto-dns yes ipv6.ignore-auto-dns yes]
# if [resolvectl status] network manager keeps overwriting global dns settings for HOME network
echo "Configuring DNS-over-TLS (Cloudflare & Google)..."
# systemctl enable --now NetworkManager.service

# Install NetworkManager hook
NM_DNS_SOURCE="$SCRIPT_DIR/.config/NetworkManager/conf.d/dns.conf"
NM_DNS_TARGET="/etc/NetworkManager/conf.d/dns.conf"
# install -Dm644 "$NM_DNS_SOURCE" "$NM_DNS_TARGET"

# Install systemd-resolved DoT config
RESOLVED_SOURCE="$SCRIPT_DIR/.config/systemd/resolved.conf.d/dot.conf"
RESOLVED_TARGET="/etc/systemd/resolved.conf.d/dot.conf"
# install -Dm644 "$RESOLVED_SOURCE" "$RESOLVED_TARGET"

# Symlink system resolv.conf to the stub resolver
# ln -rsf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf

# Enable and restart services
# systemctl enable --now systemd-resolved.service
# systemctl restart NetworkManager

echo "DNS-over-TLS configured and activated."
# ---------------------------------------

# ---------------------------------------
echo "Configuring firewalld..."
# systemctl enable --now firewalld.service

# firewall-cmd --zone=public --remove-service=ssh --permanent
# firewall-cmd --reload
echo "Firewall locked down (SSH removed)."
# ---------------------------------------

# ---------------------------------------
# Enable fstrim timer
echo "Enabling fstrim timer..."
# sudo systemctl enable --now fstrim.timer
# ---------------------------------------


# ---------------------------------------
# Optimize zram configurations
# IMPORTANT: disable zswap if enabled
SYSCTL_ZRAM_SOURCE="$SCRIPT_DIR/.config/sysctl.d/99-zram.conf"
SYSCTL_ZRAM_TARGET="/etc/sysctl.d/99-zram.conf"
# sudo install -Dm644 "$SYSCTL_ZRAM_SOURCE" "$SYSCTL_ZRAM_TARGET"

# Apply the kernel parameters immediately
# sudo sysctl --system

ZRAM_GEN_SOURCE="$SCRIPT_DIR/.config/systemd/zram-generator.conf.d/zram.conf"
ZRAM_GEN_TARGET="/etc/systemd/zram-generator.conf.d/zram.conf"

# sudo install -Dm644 "$ZRAM_GEN_SOURCE" "$ZRAM_GEN_TARGET"

# Reload systemd and restart the ZRAM device to apply changes
# sudo systemctl daemon-reload
# sudo systemctl restart systemd-zram-setup@zram0.service
# ---------------------------------------

# RECOMMENDATION: run clamshell setup separately
# ---------------------------------------
echo "Configuring logind clamshell behavior..."

SOURCE_CONF="$SCRIPT_DIR/.config/systemd/logind.conf.d/clamshell.conf"
TARGET_CONF="/etc/systemd/logind.conf.d/clamshell.conf"

# sudo install -Dm644 "$SOURCE_CONF" "$TARGET_CONF"
# systemctl restart systemd-logind
# ---------------------------------------

# ---------------------------------------
echo "Enabling Docker service..."
# systemctl enable --now docker.service

echo "Adding $USERNAME to the docker group..."
# usermod -aG docker "$USERNAME"
# ---------------------------------------

# =============================
# AUR HELPER & AUR PACKAGES
# =============================

echo "Installing AUR Helper (yay)..."
# sudo -u "$USERNAME" bash -c '
#    cd /tmp
#    git clone https://aur.archlinux.org/yay-bin.git
#    cd yay-bin
#    makepkg -si --noconfirm
#'

# Not installing aur packages here

# =============================
# CLEANUP & FINISH
# =============================
echo "Cleaning up..."
# rm -rf /tmp/yay-bin
# pacman -Scc --noconfirm

# SET UP GIT PROFILE
echo "Configuring Git..."
# sudo -u "$USERNAME" bash -c "
#     git config --global user.name '$USERNAME'
#     git config --global user.email '$EMAIL'
#     git config --global init.defaultBranch main
# "

# RUST TOOLCHAIN SETUP
echo "Initializing Rust toolchain..."

# sudo -u "$USERNAME" bash -c "
#     rustup default stable
# "

# STOW SETUP
# 3. Clone and apply dotfiles
echo "Cloning and applying dotfiles..."
# sudo -u "$USERNAME" bash -c "
#     # Ensure the repository is cloned
#     if [ ! -d ~/dotfiles ]; then
#         echo 'Cloning dotfiles repository...'
#         git clone git@github.com:$USERNAME/dotfiles.git ~/dotfiles
#     fi
#
#     # Clean up default skeleton files to prevent Stow conflict errors
#     echo 'Removing default bash files...'
#     rm -f ~/.bashrc ~/.bash_profile ~/.bash_logout
#
#     # Navigate to the repo and Stow specific folders 
#     # (Avoids stowing the whole directory which caused the folder symlink bug)
#     echo 'Stowing configurations...'
#     cd ~/dotfiles
#     stow zsh bash fastfetch nvim common starship tmux hyprland kitty rofi waybar clang
#
#     echo 'Dotfiles applied successfully!'
# "
