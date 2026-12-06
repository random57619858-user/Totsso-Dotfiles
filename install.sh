#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES_DIR
export SCRIPTS_DIR="$DOTFILES_DIR/scripts"

AUTO_INSTALL=false
COMPOSITOR=""
THEME="modern"
export AUTO_INSTALL COMPOSITOR THEME

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

Options:
  -y, --yes            Unattended mode: accept every prompt and the recommended app
      --sway           Install the Sway session
      --hyprland       Install the Hyprland session
      --niri           Install the Niri session
      --theme <name>   Default theme: modern (default), retrowave or aurora
  -h, --help           Show this help

Without a compositor option the installer asks, suggesting the one that matches
the detected init system (OpenRC -> Sway, systemd -> Hyprland). Niri is available
with --niri on either init.
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        -y|--yes) AUTO_INSTALL=true ;;
        --sway) COMPOSITOR="sway" ;;
        --hyprland|--hypr) COMPOSITOR="hyprland" ;;
        --niri) COMPOSITOR="niri" ;;
        --theme)
            shift
            THEME="${1:-}"
            if [ -z "$THEME" ]; then
                printf 'Missing value for --theme\n\n' >&2
                usage >&2
                exit 1
            fi
            ;;
        -h|--help) usage; exit 0 ;;
        *)
            printf 'Unknown option: %s\n\n' "$1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

export AUTO_INSTALL COMPOSITOR THEME

exec > >(tee -a "$DOTFILES_DIR/install.log") 2>&1

. "$SCRIPTS_DIR/common.sh"
. "$SCRIPTS_DIR/detect.sh"
. "$SCRIPTS_DIR/packages.sh"
. "$SCRIPTS_DIR/checks.sh"
. "$SCRIPTS_DIR/services.sh"
. "$SCRIPTS_DIR/deploy.sh"
. "$SCRIPTS_DIR/optional.sh"

trap 'fail "Error on line $LINENO. Check $DOTFILES_DIR/install.log for details."' ERR

prune_backups

banner

check_not_root
detect_environment
environment_summary
check_environment
select_compositor
report_existing_sessions
validate_compositor
check_seat_stack
check_graphics_stack
select_portal_backend
select_polkit_agent
check_compositor_extras
check_stack_summary
check_requirements
ensure_sudo
ensure_tools
prepare_multilib
update_system
ensure_aur_helper
install_base_packages
install_graphics_packages
install_compositor_packages
services_audio
services_session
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
