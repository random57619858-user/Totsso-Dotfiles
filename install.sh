#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES_DIR
export SCRIPTS_DIR="$DOTFILES_DIR/scripts"

AUTO_INSTALL=false
COMPOSITOR=""
export AUTO_INSTALL COMPOSITOR

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

Options:
  -y, --yes            Unattended mode: accept every prompt and the recommended app
      --sway           Install the Sway session
      --hyprland       Install the Hyprland session
  -h, --help           Show this help

Without a compositor option the installer asks, suggesting the one that matches
the detected init system (OpenRC -> Sway, systemd -> Hyprland).
EOF
}

for argument in "$@"; do
    case "$argument" in
        -y|--yes) AUTO_INSTALL=true ;;
        --sway) COMPOSITOR="sway" ;;
        --hyprland|--hypr) COMPOSITOR="hyprland" ;;
        -h|--help) usage; exit 0 ;;
        *)
            printf 'Unknown option: %s\n\n' "$argument" >&2
            usage >&2
            exit 1
            ;;
    esac
done

export AUTO_INSTALL COMPOSITOR

exec > >(tee -a "$DOTFILES_DIR/install.log") 2>&1

. "$SCRIPTS_DIR/common.sh"
. "$SCRIPTS_DIR/detect.sh"
. "$SCRIPTS_DIR/packages.sh"
. "$SCRIPTS_DIR/services.sh"
. "$SCRIPTS_DIR/deploy.sh"
. "$SCRIPTS_DIR/optional.sh"

trap 'fail "Error on line $LINENO. Check $DOTFILES_DIR/install.log for details."' ERR

banner

check_not_root
detect_environment
environment_summary
check_environment
select_compositor
validate_compositor
check_requirements
ensure_sudo
ensure_tools
prepare_multilib
update_system
ensure_aur_helper
install_base_packages
install_compositor_packages
install_matugen || warn "matugen could not be built; wallpaper theming will be unavailable."
services_audio
install_nerd_font || warn "JetBrainsMono Nerd Font is missing; install it manually to see the icons."
install_icons || warn "Fluent icons are missing; install them manually to see app icons."
configure_gtk
configure_shell
configure_autostart
install_printer_support
install_flatpak
install_optional_apps
setup_all_dotfiles
services_portal_reload

if [ -n "${SUDO_KEEPALIVE_PID:-}" ]; then
    kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true
fi

finish_install
