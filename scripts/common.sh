#!/usr/bin/env bash

ESC=$(printf '\033')
RESET="${ESC}[0m"
BOLD="${ESC}[1m"
DIM="${ESC}[2m"
UNDERLINE="${ESC}[4m"

GREEN="${ESC}[38;5;114m"
CYAN="${ESC}[38;5;117m"
YELLOW="${ESC}[38;5;221m"
BLUE="${ESC}[38;5;111m"
RED="${ESC}[38;5;203m"
MAGENTA="${ESC}[38;5;176m"
GRAY="${ESC}[38;5;242m"
WHITE="${ESC}[38;5;255m"

COMPOSITOR="${COMPOSITOR:-}"
DISTRO_ID="${DISTRO_ID:-unknown}"
DISTRO_NAME="${DISTRO_NAME:-unknown}"
DISTRO_LIKE="${DISTRO_LIKE:-}"
DISTRO_FAMILY="${DISTRO_FAMILY:-unknown}"
INIT_SYSTEM="${INIT_SYSTEM:-unknown}"
AUTO_INSTALL="${AUTO_INSTALL:-false}"
LOG_FILE="$DOTFILES_DIR/install.log"

AUR_QUEUE=()
AUR_HELPER=""
PREPARED_TARGETS=()
INSTALL_NOTES=()
SESSION_PACKAGES=()

banner() {
    clear 2>/dev/null || true
    echo -e "${CYAN}${BOLD}"
    echo '   ████████╗ ██████╗ ████████╗███████╗███████╗ ██████╗ '
    echo '   ╚══██╔══╝██╔═══██╗╚══██╔══╝██╔════╝██╔════╝██╔═══██╗'
    echo '      ██║   ██║   ██║   ██║   ███████╗███████╗██║   ██║'
    echo '      ██║   ██║   ██║   ██║   ╚════██║╚════██║██║   ██║'
    echo '      ██║   ╚██████╔╝   ██║   ███████║███████║╚██████╔╝'
    echo '      ╚═╝    ╚═════╝    ╚═╝   ╚══════╝╚══════╝ ╚═════╝ '
    echo -e "${RESET}"
    echo -e "${GRAY}   ──────────────────────────────────────────────────${RESET}"
    echo -e "   ${WHITE}${BOLD} Dotfiles Installer${RESET}"
    echo -e "   ${DIM}${GRAY}   Sway · Hyprland${RESET}"
    echo -e "${GRAY}   ──────────────────────────────────────────────────${RESET}\n"
}

info()  { echo -e "\n ${BLUE}${BOLD} ${WHITE}${1}${RESET}"; }
ok()    { echo -e " ${GREEN} ${WHITE}${1}${RESET}"; }
warn()  { echo -e " ${YELLOW} ${WHITE}${1}${RESET}"; }
fail()  { echo -e " ${RED} ${WHITE}${1}${RESET}" >&2; }

note() {
    local entry
    for entry in "${INSTALL_NOTES[@]}"; do
        [ "$entry" = "$1" ] && return 0
    done
    INSTALL_NOTES+=("$1")
}

step() {
    echo -e "\n${MAGENTA}${BOLD} ── ${1} ${RESET}${GRAY}────────────────────────────────────────${RESET}"
}

has_tty() {
    { exec 3<>/dev/tty; } 2>/dev/null
}

confirm() {
    if [ "$AUTO_INSTALL" = true ]; then return 0; fi
    local msg="$1" reply=""
    if ! has_tty; then
        warn "No terminal available for the prompt; answering no."
        return 1
    fi
    printf "\n %b%s%b %b[y/N]%b " "${YELLOW}${BOLD}" "$msg" "$WHITE" "$GRAY" "$RESET" >&3
    read -r reply <&3 || reply=""
    printf "\n" >&3
    exec 3>&-
    [[ "${reply:-}" =~ ^[yYsS]$ ]]
}

ask() {
    local msg="$1" default="${2:-}"
    local reply=""
    if [ "$AUTO_INSTALL" = true ] || ! has_tty; then
        printf '%s' "$default"
        return 0
    fi
    printf "\n %b%s%b %b[%s]%b " "${YELLOW}${BOLD}" "$msg" "$WHITE" "$GRAY" "${default:-}" "${RESET}" >&3
    read -r reply <&3 || reply=""
    printf "\n" >&3
    exec 3>&-
    [ -z "$reply" ] && reply="$default"
    printf '%s' "$reply"
}

choose_one() {
    local prompt="$1"
    shift
    local total="$#" i=1 opt reply=""

    if [ "$AUTO_INSTALL" = true ]; then
        printf "1\n"
        return 0
    fi

    if ! has_tty; then
        printf "0\n"
        return 0
    fi

    printf "\n %b%s%b\n" "${WHITE:-}" "$prompt" "${RESET:-}" >&3
    printf " %b  0) Skip%b\n" "${GRAY:-}" "${RESET:-}" >&3
    for opt in "$@"; do
        printf " %b  %d) %b%s%b\n" "${GRAY:-}" "$i" "${WHITE:-}" "$opt" "${RESET:-}" >&3
        i=$((i + 1))
    done

    printf " %b%b%bChoose [0-%d]%b:%b " "${YELLOW:-}" "${BOLD:-}" "${WHITE:-}" "$total" "${GRAY:-}" "${RESET:-}" >&3
    read -r reply <&3 || reply=""
    reply="${reply//[[:space:]]/}"
    printf "\n" >&3
    exec 3>&-

    if ! [[ "$reply" =~ ^[0-9]+$ ]] || [ "$reply" -lt 0 ] || [ "$reply" -gt "$total" ]; then
        printf "0\n"
        return 0
    fi

    printf "%s\n" "$reply"
}

CLEANUP_DIRS=()
cleanup() {
    local d
    for d in "${CLEANUP_DIRS[@]}"; do
        [ -n "$d" ] && [ -d "$d" ] && rm -rf "$d"
    done
}
trap cleanup EXIT

mktemp_tracked() {
    local d
    d="$(mktemp -d)"
    CLEANUP_DIRS+=("$d")
    printf '%s' "$d"
}

BACKUP_ROOT="$DOTFILES_DIR/backup/$(date +%Y%m%d-%H%M%S)"
BACKUP_READY=false

ensure_backup_root() {
    [ "$BACKUP_READY" = true ] && return 0
    mkdir -p "$BACKUP_ROOT"
    BACKUP_READY=true
}

prune_backups() {
    local keep=5 total remove dir
    [ -d "$DOTFILES_DIR/backup" ] || return 0
    total="$(find "$DOTFILES_DIR/backup" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)"
    [ "$total" -gt "$keep" ] || return 0
    remove=$((total - keep))
    while IFS= read -r dir; do
        [ -n "$dir" ] || continue
        rm -rf "$dir"
    done < <(find "$DOTFILES_DIR/backup" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | head -n "$remove")
}

validate_name() {
    case "$1" in
        ""|*/*|.|..) fail "Invalid backup target: $1"; return 1 ;;
    esac
    return 0
}

prepare_target() {
    local name="$1" dest="$2" prepared
    validate_name "$name" || return 1

    for prepared in "${PREPARED_TARGETS[@]}"; do
        [ "$prepared" = "$name" ] && return 0
    done
    PREPARED_TARGETS+=("$name")

    if [ ! -e "$dest" ] && [ ! -L "$dest" ]; then
        return 0
    fi

    if confirm "Back up your current $name configuration?"; then
        ensure_backup_root
        mkdir -p "$BACKUP_ROOT/$name"
        if [ -d "$dest" ]; then
            cp -a "$dest/." "$BACKUP_ROOT/$name/" 2>/dev/null || warn "Could not fully back up $name."
        else
            cp -a "$dest" "$BACKUP_ROOT/$name/" 2>/dev/null || warn "Could not back up $name."
        fi
        ok "Saved $name to $BACKUP_ROOT/$name"
    fi
}

copy_file() {
    local src="$1" dest="$2" name="$3"
    if [ ! -e "$src" ]; then
        warn "Source not found: $src (skipping $name)"
        return 0
    fi
    prepare_target "$name" "$dest"
    mkdir -p "$(dirname "$dest")"
    if [ -L "$dest" ]; then rm -f "$dest"; fi
    cp -f "$src" "$dest"
}

copy_tree() {
    local src="$1" dest="$2" name="$3"
    if [ ! -d "$src" ]; then
        warn "Source not found: $src (skipping $name)"
        return 0
    fi
    prepare_target "$name" "$dest"
    mkdir -p "$dest"
    cp -rf "$src/." "$dest/"
}

render_template() {
    local src="$1" dest="$2"
    shift 2
    local tmp
    if [ ! -f "$src" ]; then
        warn "Template not found: $src"
        return 0
    fi
    tmp="$(mktemp_tracked)/render"
    cp -f "$src" "$tmp"
    while [ "$#" -ge 2 ]; do
        TOKEN="$1" VALUE="$2" awk '
            {
                line = $0
                token = ENVIRON["TOKEN"]
                value = ENVIRON["VALUE"]
                while ((pos = index(line, token)) > 0) {
                    line = substr(line, 1, pos - 1) value substr(line, pos + length(token))
                }
                print line
            }' "$tmp" > "$tmp.new" && mv -f "$tmp.new" "$tmp"
        shift 2
    done
    mkdir -p "$(dirname "$dest")"
    cp -f "$tmp" "$dest"
}

render_block_template() {
    local src="$1" dest="$2" token="$3" block_file="$4"
    if [ ! -f "$src" ]; then
        warn "Template not found: $src"
        return 0
    fi
    if [ ! -f "$block_file" ]; then
        warn "Template block not found: $block_file"
        return 0
    fi
    mkdir -p "$(dirname "$dest")"
    awk -v token="$token" -v block="$block_file" '
        {
            if (index($0, token) > 0) {
                while ((getline line < block) > 0) print line
                close(block)
                rest = $0
                gsub(token, "", rest)
                if (rest != "") print rest
                next
            }
            print
        }' "$src" > "$dest"
}

install_nerd_font() {
    step "Installing fonts"
    if command -v fc-list >/dev/null 2>&1 && fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd Font"; then
        ok "JetBrainsMono Nerd Font is already installed."
        return 0
    fi

    info "Downloading JetBrainsMono Nerd Font..."
    local tmp
    tmp="$(mktemp_tracked)"
    mkdir -p "$HOME/.local/share/fonts"

    if wget -q --show-progress "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/JetBrainsMono.zip" -O "$tmp/JetBrainsMono.zip"; then
        if unzip -q -o "$tmp/JetBrainsMono.zip" -d "$HOME/.local/share/fonts/"; then
            fc-cache -fv >/dev/null 2>&1 || true
            ok "JetBrainsMono Nerd Font installed."
        else
            fail "Failed to unzip the font file. The download might be corrupted."
            return 1
        fi
    else
        fail "Failed to download the font. Check your internet connection or the URL."
        return 1
    fi
}

install_matugen() {
    step "Installing matugen"

    if command -v matugen >/dev/null 2>&1 || [ -x "$HOME/.cargo/bin/matugen" ]; then
        ok "matugen is already installed."
        return 0
    fi

    if ! command -v cargo >/dev/null 2>&1; then
        info "cargo not found. Installing rustup..."
        repo_install rustup || return 1
        rustup default stable >/dev/null 2>&1 || true
    fi

    if [ -f "$HOME/.cargo/env" ]; then
        . "$HOME/.cargo/env"
    fi
    export PATH="$HOME/.cargo/bin:$PATH"

    if ! command -v cargo >/dev/null 2>&1; then
        fail "cargo is still not available. Could not install matugen."
        return 1
    fi

    info "Building and installing matugen via cargo (this may take a while)..."
    if cargo install matugen --locked; then
        ok "matugen installed at $HOME/.cargo/bin/matugen"
    else
        fail "Failed to install matugen via cargo."
        return 1
    fi
}

install_icons() {
    step "Installing icons"
    if compgen -G "$HOME/.local/share/icons/Fluent*" >/dev/null 2>&1; then
        ok "Fluent icon theme is already installed."
        return 0
    fi
    local tmp
    tmp="$(mktemp_tracked)"
    info "Cloning Fluent Icon Theme..."
    if git clone --depth=1 https://github.com/vinceliuice/Fluent-icon-theme "$tmp/Fluent-icon-theme" >/dev/null 2>&1; then
        info "Applying icons..."
        ( cd "$tmp/Fluent-icon-theme" && chmod +x install.sh && ./install.sh -d "$HOME/.local/share/icons" ) >/dev/null 2>&1 || true
        ok "Fluent icons installed."
    else
        warn "Failed to clone Fluent-icon-theme; skipping."
        return 1
    fi
}

trizen_enable_sudoloop() {
    local conf="${XDG_CONFIG_HOME:-$HOME/.config}/trizen/trizen.conf"
    [ -f "$conf" ] || return 0
    sed -i -E 's/^([[:space:]]*sudo_autorepeat[[:space:]]*)=>[[:space:]]*0,/\1=> 1,/' "$conf"
    sed -i -E 's/^([[:space:]]*sudo_autorepeat_at_runtime[[:space:]]*)=>[[:space:]]*0,/\1=> 1,/' "$conf"
    ok "trizen sudo_autorepeat enabled."
}

apply_default_wallpaper() {
    local dir="$1"
    local picker="$HOME/.config/rofi/wallpaper.sh"
    local default_wall=""

    [ -d "$dir" ] || return 0

    if [ -f "$dir/Kita.png" ]; then
        default_wall="$dir/Kita.png"
    else
        default_wall="$(find "$dir" -maxdepth 1 -type f \
            \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) 2>/dev/null |
            sort | head -n1)"
    fi

    [ -n "$default_wall" ] || { warn "No wallpapers found; skipping palette generation."; return 0; }

    if [ ! -x "$picker" ]; then
        warn "Wallpaper script not found; skipping palette generation."
        return 0
    fi

    info "Applying default wallpaper and generating the color palette..."
    if "$picker" set "$default_wall" >/dev/null 2>&1; then
        ok "Palette generated from $(basename "$default_wall")."
    else
        warn "Could not generate the palette from $(basename "$default_wall")."
    fi
}

ensure_mako_config() {
    local conf="$HOME/.config/mako/config"

    [ -s "$conf" ] && return 0

    warn "mako config is missing; writing a minimal fallback."
    mkdir -p "$(dirname "$conf")"
    cat > "$conf" <<'EOF'
include=colors.conf

default-timeout=5000
ignore-timeout=1
max-visible=3
anchor=top-center

width=350
margin=48
padding=15
border-size=2
border-radius=6
font=monospace 10
format=<b>%s</b>\n%b

[mode=do-not-disturb]
invisible=1
EOF
}

session_command() {
    case "$COMPOSITOR" in
        sway) printf 'dbus-run-session sway' ;;
        hyprland) printf 'dbus-run-session Hyprland' ;;
        *) printf 'dbus-run-session sway' ;;
    esac
}

installed_sessions() {
    local found=()
    [ -f "$HOME/.config/sway/config" ] && found+=(sway)
    [ -f "$HOME/.config/hypr/hyprland.lua" ] && found+=(hyprland)
    if [ "${#found[@]}" -eq 0 ]; then
        printf '%s' "$COMPOSITOR"
        return 0
    fi
    printf '%s' "${found[*]}"
}

finish_install() {
    local session_cmd entry
    session_cmd="$(session_command)"

    echo -e "\n${GRAY}   ──────────────────────────────────────────────${RESET}"
    echo -e "   ${GREEN}${BOLD}  Installation complete${RESET}\n"
    printf '   %b%-11s%b %b%s%b %b(%s)%b\n' "$GRAY" "Compositor" "$RESET" "$BOLD" "$COMPOSITOR" "$RESET" "$DIM" "$INIT_SYSTEM" "$RESET"
    printf '   %b%-11s%b %b%s%b\n' "$GRAY" "Theme" "$RESET" "$BOLD" "${THEME:-modern}" "$RESET"
    printf '   %b%-11s%b %b%s%b\n' "$GRAY" "Sessions" "$RESET" "$WHITE" "$(installed_sessions)" "$RESET"
    printf '   %b%-11s%b %b%s%b\n' "$GRAY" "Portal" "$RESET" "$WHITE" "${PORTAL_BACKEND:-none}" "$RESET"
    printf '   %b%-11s%b %b%s%b\n' "$GRAY" "Polkit" "$RESET" "$WHITE" "${POLKIT_PACKAGE:-none}" "$RESET"
    printf '   %b%-11s%b %b%s%b\n' "$GRAY" "GPU" "$RESET" "$WHITE" "${GPU_VENDOR:-unknown}" "$RESET"

    if [ "${#INSTALL_NOTES[@]}" -gt 0 ]; then
        echo -e "\n   ${YELLOW}${BOLD} Notes${RESET}"
        for entry in "${INSTALL_NOTES[@]}"; do
            printf '   %b•%b %s\n' "$YELLOW" "$RESET" "$entry"
        done
    fi

    echo -e "\n${GRAY}   ──────────────────────────────────────────────${RESET}"
    printf '   %bStart the session:%b %b%s%b\n' "$WHITE" "$RESET" "$BOLD" "$session_cmd" "$RESET"
    printf '   %bSwitch session:%b    %b./install.sh --sway%b or %b./install.sh --hyprland%b\n' "$WHITE" "$RESET" "$BOLD" "$RESET" "$BOLD" "$RESET"
    printf '   %bChange theme:%b      %bSUPER+T%b or %b%s set <theme>%b\n' "$WHITE" "$RESET" "$BOLD" "$RESET" "$BOLD" "$HOME/.config/totsso/scripts/themes.sh" "$RESET"
    echo -e "${GRAY}   ──────────────────────────────────────────────${RESET}"
    if [ -d "$BACKUP_ROOT" ]; then
        printf '   %bBackups:%b %s\n' "$CYAN" "$RESET" "$BACKUP_ROOT"
    else
        printf '   %bBackups:%b nothing had to be replaced\n' "$CYAN" "$RESET"
    fi
    printf '   %bLogs:%b    %s\n\n' "$CYAN" "$RESET" "$LOG_FILE"
}
