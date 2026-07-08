#!/usr/bin/env bash
# ============================================================
#  Fedora 44 KDE Plasma — Automated System Setup Script
#  Optimised for: KDE Plasma 6.6 + Intel N100 (Alder Lake)
#  Verified and tested on Fedora 44 — June 2026
#
#  GitHub: https://github.com/YOUR_USERNAME/YOUR_REPO
#  License: MIT
#
#  Usage: sudo bash fedora-setup.sh
#
#  Fedora 44 specific notes:
#  - Uses DNF5 exclusively (no legacy DNF4 syntax)
#  - neofetch replaced with fastfetch
#  - nodejs22 / nodejs22-npm (not nodejs / npm)
#  - fd-find (not fd)
#  - java-25-openjdk-devel (Fedora 44 ships Java 25, not 21)
#  - Group names: development-tools / c-development (lowercase hyphenated)
#  - 7zip replaces legacy p7zip/p7zip-plugins
# ============================================================
set -euo pipefail

# ── Colors ──────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

log()  { echo -e "${GREEN}[✔]${RESET} $*"; }
info() { echo -e "${CYAN}[→]${RESET} $*"; }
warn() { echo -e "${YELLOW}[!]${RESET} $*"; }
die()  { echo -e "${RED}[✘]${RESET} $*" >&2; exit 1; }

banner() {
  echo -e "${BOLD}${CYAN}"
  echo "╔════════════════════════════════════════════════════╗"
  echo "║   Fedora 44 KDE Setup — Intel N100 Edition        ║"
  echo "║   Tailscale · Dev Tools · Media · KDE Extras      ║"
  echo "╚════════════════════════════════════════════════════╝"
  echo -e "${RESET}"
}

# ── Root check ───────────────────────────────────────────────
[[ $EUID -ne 0 ]] && die "Run as root: sudo bash fedora-setup.sh"

banner

# ── Fedora version check ─────────────────────────────────────
FEDORA_VER=$(rpm -E %fedora)
[[ "$FEDORA_VER" -lt 44 ]] && warn "This script is optimised for Fedora 44. You are on Fedora ${FEDORA_VER} — continuing anyway."
info "Fedora version: ${BOLD}${FEDORA_VER}${RESET}"

REAL_USER="${SUDO_USER:-$(logname 2>/dev/null || echo '')}"
[[ -z "$REAL_USER" ]] && die "Cannot determine the real user. Set SUDO_USER."
USER_HOME=$(eval echo "~$REAL_USER")
info "Setting up system for user: ${BOLD}$REAL_USER${RESET}"

# ── Fedora 44 uses DNF5 exclusively ──────────────────────────
# DNF5 syntax: config-manager addrepo --from-repofile=<url>
dnf_add_repo() {
  dnf config-manager addrepo --from-repofile="$1" --overwrite
}

echo ""

# ── 1. System Check & Full Update ────────────────────────────
info "Step 1/10 — System update & upgrade"
info "  → Checking for available updates..."
dnf check-update || true
info "  → Applying all updates and upgrades..."
dnf upgrade --refresh -y
log "System fully updated and upgraded"

# ── 2. RPM Fusion (Free + Non-Free) ──────────────────────────
# Source: https://rpmfusion.org/Configuration
info "Step 2/10 — Enabling RPM Fusion repositories"
dnf install -y \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm" \
  || warn "RPM Fusion already installed or failed — continuing"

# AppStream data for KDE Discover
dnf install -y rpmfusion-free-appstream-data rpmfusion-nonfree-appstream-data 2>/dev/null || true
log "RPM Fusion enabled"

# ── 3. Essential CLI & System Packages ───────────────────────
# NOTE: On Fedora 44 use fd-find (not fd) and fastfetch (not neofetch)
#       7zip replaces legacy p7zip/p7zip-plugins
info "Step 3/10 — Installing essential packages"
dnf install -y \
  7zip \
  bash-completion \
  bat \
  btop \
  curl \
  dnf-plugins-core \
  fd-find \
  fastfetch \
  fzf \
  git \
  git-lfs \
  gnupg2 \
  htop \
  jq \
  lsof \
  man-db \
  nano \
  ncdu \
  neovim \
  net-tools \
  NetworkManager-tui \
  openssl \
  ripgrep \
  rsync \
  screen \
  strace \
  tmux \
  tree \
  unzip \
  vim \
  wget \
  which \
  zip \
  zsh
log "Essential packages installed"

# ── 4. Development Tools ─────────────────────────────────────
# NOTE: Fedora 44 DNF5 group names are lowercase hyphenated
# NOTE: nodejs22/nodejs22-npm (not nodejs/npm) on Fedora 44
# NOTE: java-25-openjdk-devel (Fedora 44 ships Java 25, not 21)
info "Step 4/10 — Installing development tools"

dnf group install -y development-tools c-development

dnf install -y \
  cargo \
  clang \
  cmake \
  gcc \
  gcc-c++ \
  golang \
  java-25-openjdk-devel \
  make \
  nodejs22 \
  nodejs22-npm \
  python3 \
  python3-pip \
  python3-virtualenv \
  ruby \
  rust

# Container tools
dnf install -y \
  podman \
  podman-compose \
  buildah \
  skopeo

# Docker CE — official repo
# Source: https://developer.fedoraproject.org/tools/docker/docker-installation.html
info "  → Adding Docker CE repository"
dnf_add_repo "https://download.docker.com/linux/fedora/docker-ce.repo" 2>/dev/null || true
dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin \
  || warn "Docker CE install failed — check repo compatibility with Fedora ${FEDORA_VER}"
systemctl enable --now docker 2>/dev/null || true
usermod -aG docker "$REAL_USER" 2>/dev/null || true
log "Development tools installed"

# ── 5. Tailscale ─────────────────────────────────────────────
# Source: https://pkgs.tailscale.com/stable/
info "Step 5/10 — Installing Tailscale"
dnf_add_repo "https://pkgs.tailscale.com/stable/fedora/tailscale.repo" 2>/dev/null || true
dnf install -y tailscale
systemctl enable --now tailscaled
log "Tailscale installed and daemon started"
echo ""
warn "╔══════════════════════════════════════════════════════╗"
warn "║  Run 'sudo tailscale up' after setup to authenticate ║"
warn "╚══════════════════════════════════════════════════════╝"
echo ""

# ── 6. Intel N100 Graphics & Hardware Acceleration ───────────
# Intel Alder Lake UHD Graphics — full VA-API stack
# Fedora 44 ships Kernel 7.0 with excellent Alder Lake support
info "Step 6/10 — Intel N100 (Alder Lake) graphics & hardware acceleration"
dnf install -y \
  intel-media-driver \
  intel-gpu-tools \
  libva \
  libva-utils \
  libva-intel-driver \
  mesa-dri-drivers \
  mesa-vulkan-drivers \
  mesa-va-drivers \
  vulkan-tools \
  xorg-x11-drv-intel \
  || warn "Some Intel graphics packages failed — continuing"

# Set iHD as the VA-API driver system-wide (correct for N100 / Alder Lake)
cat > /etc/profile.d/intel-vaapi.sh <<'EOF'
# Intel VA-API hardware acceleration — N100 / Alder Lake (iHD driver)
export LIBVA_DRIVER_NAME=iHD
EOF
log "Intel N100 graphics drivers installed, VA-API configured (iHD)"

# ── 7. Media Codecs ──────────────────────────────────────────
info "Step 7/10 — Installing media codecs"
dnf install -y \
  ffmpeg \
  gstreamer1-plugins-bad-free \
  gstreamer1-plugins-bad-freeworld \
  gstreamer1-plugins-base \
  gstreamer1-plugins-good \
  gstreamer1-plugins-ugly \
  gstreamer1-vaapi \
  lame \
  mpv \
  vlc \
  || warn "Some media packages may have failed — check manually"
log "Media codecs installed"

# ── 8. KDE Plasma 6.6 Extras ─────────────────────────────────
# Fedora 44 ships KDE Plasma 6.6 with Plasma Login Manager (replaces SDDM)
info "Step 8/10 — Installing KDE Plasma 6.6 extras"
dnf install -y \
  ark \
  kate \
  kdeconnect \
  kdeplasma-addons \
  plasma-discover-flatpak \
  plasma-browser-integration \
  || warn "Some KDE packages failed — continuing"

# KDE Connect firewall rules
if command -v firewall-cmd &>/dev/null; then
  firewall-cmd --permanent --add-service=kdeconnect 2>/dev/null || \
  firewall-cmd --permanent --add-port=1714-1764/tcp --add-port=1714-1764/udp 2>/dev/null || true
  firewall-cmd --reload 2>/dev/null || true
  log "  KDE Connect firewall ports opened"
fi
log "KDE Plasma 6.6 extras installed"

# ── 9. Flatpak & Apps ────────────────────────────────────────
info "Step 9/10 — Configuring Flatpak"
dnf install -y flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

info "  → Installing Flatpak apps"
FLATPAK_APPS=(
  "com.brave.Browser"
  "com.discordapp.Discord"
  "com.github.tchx84.Flatseal"
  "com.vscodium.codium"
  "io.github.flattool.Warehouse"
  "io.github.shiftey.Desktop"
  "org.gimp.GIMP"
  "org.kde.kdenlive"
  "org.kde.krita"
  "org.libreoffice.LibreOffice"
)

for app in "${FLATPAK_APPS[@]}"; do
  flatpak install -y --noninteractive flathub "$app" 2>/dev/null \
    && log "  Installed: $app" \
    || warn "  Skipped (not found or failed): $app"
done

# ── 10. System Tweaks ────────────────────────────────────────
info "Step 10/10 — Applying system tweaks"

# Faster DNF5
DNF_CONF="/etc/dnf/dnf.conf"
grep -q "^max_parallel_downloads" "$DNF_CONF" \
  || echo "max_parallel_downloads=10" >> "$DNF_CONF"
grep -q "^fastestmirror" "$DNF_CONF" \
  || echo "fastestmirror=true" >> "$DNF_CONF"
log "  DNF5 tuned (parallel downloads, fastest mirror)"

# Kernel tweaks for N100 mini PC
cat > /etc/sysctl.d/99-fedora-setup.conf <<EOF
# Tuned by fedora-setup.sh — Intel N100 mini PC / Fedora 44
vm.swappiness = 10
net.core.rmem_max = 134217728
net.core.wmem_max = 134217728
vm.dirty_ratio = 10
vm.dirty_background_ratio = 5
EOF
sysctl --system &>/dev/null
log "  Kernel sysctl tweaks applied"

# fstrim for NVMe/SSD
systemctl enable fstrim.timer
log "  fstrim.timer enabled (NVMe/SSD TRIM)"

# Firewalld
systemctl enable --now firewalld
log "  Firewalld enabled"

# Oh My Zsh
if [[ ! -d "$USER_HOME/.oh-my-zsh" ]]; then
  info "  → Installing Oh My Zsh for $REAL_USER"
  sudo -u "$REAL_USER" sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
    "" --unattended 2>/dev/null \
    && log "  Oh My Zsh installed" \
    || warn "  Oh My Zsh install failed — skipping"
else
  log "  Oh My Zsh already present"
fi

chsh -s "$(which zsh)" "$REAL_USER" 2>/dev/null && log "  Default shell set to zsh" || true

# Git LFS
git lfs install --system &>/dev/null || true
log "  Git LFS initialised system-wide"

# Autoremove
dnf autoremove -y || true
log "  Orphaned packages removed"

# Reload systemd to clear any unit file warnings
systemctl daemon-reload || true
log "  systemd daemon reloaded"

# ── Done ─────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}${GREEN}╔══════════════════════════════════════════════════════════════╗${RESET}"
echo -e "${BOLD}${GREEN}║  Fedora 44 KDE setup complete! Next steps:                   ║${RESET}"
echo -e "${BOLD}${GREEN}║                                                              ║${RESET}"
echo -e "${BOLD}${GREEN}║  1. sudo tailscale up              (connect to Tailnet)      ║${RESET}"
echo -e "${BOLD}${GREEN}║  2. Open KDE Connect on your phone (pair devices)            ║${RESET}"
echo -e "${BOLD}${GREEN}║  3. Log out and back in            (group/shell changes)     ║${RESET}"
echo -e "${BOLD}${GREEN}║  4. sudo reboot                    (kernel / drivers)        ║${RESET}"
echo -e "${BOLD}${GREEN}╚══════════════════════════════════════════════════════════════╝${RESET}"
echo ""

# ── Verify installation ──────────────────────────────────────
echo -e "${CYAN}[→]${RESET} Running post-install verification..."
echo ""
MISSING=0
for pkg in bat btop fd-find fzf git neovim tmux zsh fastfetch \
           gcc gcc-c++ clang cmake golang nodejs22 nodejs22-npm python3 \
           cargo rust podman buildah skopeo \
           tailscale docker-ce intel-media-driver libva ffmpeg; do
  if ! rpm -q "$pkg" &>/dev/null; then
    echo -e "${RED}[✘]${RESET} Missing: $pkg"
    MISSING=$((MISSING + 1))
  fi
done

if [[ $MISSING -eq 0 ]]; then
  echo -e "${GREEN}[✔]${RESET} All packages verified successfully!"
else
  echo -e "${YELLOW}[!]${RESET} $MISSING package(s) missing — review output above"
fi
echo ""
