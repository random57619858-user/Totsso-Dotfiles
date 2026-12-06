#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$DOTFILES_DIR/backup"

ESC=$(printf '\033')
RESET="${ESC}[0m"
BOLD="${ESC}[1m"
GREEN="${ESC}[38;5;114m"
CYAN="${ESC}[38;5;117m"
YELLOW="${ESC}[38;5;221m"
RED="${ESC}[38;5;203m"
GRAY="${ESC}[38;5;242m"
WHITE="${ESC}[38;5;255m"

info()  { echo -e "\n ${CYAN}${BOLD} ${WHITE}${1}${RESET}"; }
ok()    { echo -e " ${GREEN} ${WHITE}${1}${RESET}"; }
warn()  { echo -e " ${YELLOW} ${WHITE}${1}${RESET}"; }
fail()  { echo -e " ${RED} ${WHITE}${1}${RESET}" >&2; }

confirm() {
    local msg="$1" reply=""
    printf "\n %b%s%b %b[y/N]%b " "${YELLOW}${BOLD}" "$msg" "$WHITE" "$GRAY" "$RESET"
    read -r reply || reply=""
    [[ "${reply:-}" =~ ^[yYsS]$ ]]
}

check_not_root() {
    if [ "$(id -u)" -eq 0 ]; then
        fail "Do not run this script as root."
        exit 1
    fi
}

remove_autostart() {
    local profile="$HOME/.bash_profile"
    [ -f "$profile" ] || profile="$HOME/.profile"
    [ -f "$profile" ] || return 0

    if grep -q "# >>> totsso session >>>" "$profile"; then
        info "Removing session autostart from $profile..."
        sed -i '/# >>> totsso session >>>/,/# <<< totsso session <<</d' "$profile"
        ok "Autostart removed."
    fi
}

uninstall_configs() {
    local dirs=("hypr" "sway" "waybar" "rofi" "kitty" "mako" "wlogout" "totsso")
    local target_dir="$HOME/.config"
    
    local latest_backup=""
    if [ -d "$BACKUP_DIR" ]; then
        latest_backup="$(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d | sort | tail -n1)"
    fi

    info "Removing Totsso-Dotfiles configurations..."
    
    for dir in "${dirs[@]}"; do
        if [ -d "$target_dir/$dir" ]; then
            rm -rf "$target_dir/$dir"
            ok "Removed $dir."
        fi
        
        if [ -n "$latest_backup" ] && [ -d "$latest_backup/$dir" ]; then
            mkdir -p "$target_dir/$dir"
            cp -a "$latest_backup/$dir/." "$target_dir/$dir/"
            ok "Restored $dir from your backup."
        fi
    done
}


check_not_root

echo -e "${GRAY}   ──────────────────────────────────────────────${RESET}"
echo -e "   ${RED}${BOLD}  Uninstalling Totsso-Dotfiles${RESET}"
echo -e "${GRAY}   ──────────────────────────────────────────────${RESET}"

echo -e "\n ${YELLOW}${BOLD} WARNING:${RESET} This will remove Totsso configurations from ~/.config."
echo -e " If you did not have a previous configuration for tools like Waybar or Hyprland,"
echo -e " they may not start or will appear empty after this.\n"

if ! confirm "Are you sure you want to continue?"; then
    warn "Uninstallation cancelled."
    exit 0
fi

remove_autostart
uninstall_configs

echo -e "\n${GRAY}   ──────────────────────────────────────────────${RESET}"
echo -e "   ${GREEN}${BOLD}  Uninstallation complete.${RESET}"
echo -e "   ${YELLOW}  Your system may need manual configuration for some tools.${RESET}"
echo -e "${GRAY}   ──────────────────────────────────────────────${RESET}"
