================================================================================
  FEDORA 44 KDE PLASMA — AUTOMATED SYSTEM SETUP SCRIPT
  Optimised for Intel N100 Mini PC
  Tested and verified on a live Fedora 44 KDE install — June 2026
================================================================================

  A single-command post-install setup script for Fedora 44 KDE Plasma Desktop.
  Installs and configures development tools, Tailscale VPN, Intel hardware
  acceleration, media codecs, KDE extras, and Flatpak applications.

--------------------------------------------------------------------------------
QUICK START
--------------------------------------------------------------------------------

  1. Download the script:
     curl -O https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/fedora-setup.sh

  2. Make it executable:
     chmod +x fedora-setup.sh

  3. Run as root:
     sudo bash fedora-setup.sh

  After the script completes:
    sudo tailscale up        (authenticate with your Tailnet)
    sudo systemctl daemon-reload
    Log out and back in      (Docker group and zsh shell changes)
    sudo reboot              (kernel tweaks and graphics drivers)

--------------------------------------------------------------------------------
REQUIREMENTS
--------------------------------------------------------------------------------

  - Fedora 44 KDE Plasma Desktop
  - Active internet connection
  - sudo / root access

--------------------------------------------------------------------------------
WHAT GETS INSTALLED
--------------------------------------------------------------------------------

  STEP 1  — Full system update and upgrade
  STEP 2  — RPM Fusion Free + Non-Free repositories
  STEP 3  — Essential CLI tools (bat, btop, fzf, ripgrep, neovim, tmux, zsh)
  STEP 4  — Development tools (GCC 16, Python, Node.js 22, Go, Rust, Docker)
  STEP 5  — Tailscale VPN (daemon installed and enabled)
  STEP 6  — Intel N100 graphics drivers and VA-API hardware acceleration
  STEP 7  — Media codecs (FFmpeg 8, GStreamer, VLC, MPV)
  STEP 8  — KDE Plasma 6.6 extras (KDE Connect, Kate, Ark, Discover Flatpak)
  STEP 9  — Flatpak apps via Flathub
  STEP 10 — System tweaks + post-install verification

--------------------------------------------------------------------------------
FLATPAK APPLICATIONS
--------------------------------------------------------------------------------

  Brave Browser              Web browser
  Discord                    Communication
  VSCodium                   Open source VS Code
  GitHub Desktop             Git GUI client
  GIMP                       Image editing
  Krita                      Digital painting (KDE native)
  Kdenlive                   Video editing (KDE native)
  LibreOffice                Office suite
  Flatseal                   Flatpak permissions manager
  Warehouse                  Flatpak app manager GUI

--------------------------------------------------------------------------------
FEDORA 44 SPECIFIC PACKAGE NAME CHANGES
--------------------------------------------------------------------------------

  These changed from previous Fedora versions and will cause failures if
  the old names are used:

  neofetch              -> fastfetch
  nodejs                -> nodejs22
  npm                   -> nodejs22-npm
  fd                    -> fd-find
  java-21-openjdk       -> java-25-openjdk-devel
  dnf groupinstall      -> dnf group install
  "Development Tools"   -> development-tools  (lowercase hyphenated)

  Post-install verification command (no output = all good):
  rpm -q bat btop fd-find fzf git neovim tmux zsh fastfetch \
    gcc gcc-c++ clang cmake golang nodejs22 nodejs22-npm python3 \
    cargo rust podman buildah skopeo \
    tailscale docker-ce intel-media-driver libva ffmpeg 2>&1 | grep "not installed"

--------------------------------------------------------------------------------
SYSTEM TWEAKS APPLIED
--------------------------------------------------------------------------------

  vm.swappiness = 10                 Reduces swap, better for SSD/NVMe
  vm.dirty_ratio = 10                Improved NVMe write performance
  vm.dirty_background_ratio = 5     Smoother background writeback
  net.core.rmem_max = 128MB         Better network buffer performance
  net.core.wmem_max = 128MB         Better network buffer performance
  fstrim.timer enabled               Weekly SSD/NVMe TRIM
  firewalld enabled                  System firewall active on boot
  DNF max_parallel_downloads = 10   Faster package installs
  DNF fastestmirror = True           Connects to fastest available mirror
  systemctl daemon-reload            Clears unit file warnings post-install

--------------------------------------------------------------------------------
VERIFIED AGAINST OFFICIAL DOCUMENTATION
--------------------------------------------------------------------------------

  Tailscale       https://pkgs.tailscale.com/stable/
  RPM Fusion      https://rpmfusion.org/Configuration
  Docker CE       https://developer.fedoraproject.org/tools/docker/
  Fedora 44       https://fedoramagazine.org/announcing-fedora-linux-44/
  KDE Plasma 44   https://fedoramagazine.org/whats-new-in-fedora-kde-plasma-desktop-44/

--------------------------------------------------------------------------------
NOTES
--------------------------------------------------------------------------------

  - Safe to run on a live system. dnf install skips already-installed packages.
  - Both Podman and Docker CE are installed. Podman is rootless by default.
  - Oh My Zsh only installs if ~/.oh-my-zsh does not already exist.
  - Flatpak apps that fail are skipped with a warning, script continues.
  - KDE Plasma 6.6 uses Plasma Login Manager (PLM), not SDDM.
  - Script runs a full package verification check at the end automatically.

--------------------------------------------------------------------------------
LICENSE
--------------------------------------------------------------------------------

  MIT — free to use, modify, and distribute.

--------------------------------------------------------------------------------
CONTRIBUTING
--------------------------------------------------------------------------------

  Pull requests welcome. If a package name changes, a repo URL moves, or a
  new Fedora version requires different syntax, please open an issue or PR.

================================================================================
