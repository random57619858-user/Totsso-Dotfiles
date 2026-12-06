#!/usr/bin/env bash

detect_environment() {
    if [ -r /etc/os-release ]; then
        . /etc/os-release
        DISTRO_ID="${ID:-unknown}"
        DISTRO_NAME="${PRETTY_NAME:-${NAME:-$DISTRO_ID}}"
        DISTRO_LIKE="${ID_LIKE:-}"
    else
        warn "/etc/os-release not found; assuming an unsupported distribution."
        DISTRO_ID="unknown"
        DISTRO_NAME="unknown"
        DISTRO_LIKE=""
    fi

    case "$DISTRO_ID $DISTRO_LIKE" in
        *arch*|*artix*) DISTRO_FAMILY="arch" ;;
        *) DISTRO_FAMILY="other" ;;
    esac

    local init_comm
    init_comm="$(ps -p 1 -o comm= 2>/dev/null | tr -d '[:space:]')"

    case "$init_comm" in
        systemd) INIT_SYSTEM="systemd" ;;
        openrc-init|openrc) INIT_SYSTEM="openrc" ;;
        runit|runit-init) INIT_SYSTEM="runit" ;;
        s6-svscan) INIT_SYSTEM="s6" ;;
        dinit) INIT_SYSTEM="dinit" ;;
        *)
            if [ -d /run/systemd/system ]; then
                INIT_SYSTEM="systemd"
            elif [ -d /run/openrc ]; then
                INIT_SYSTEM="openrc"
            else
                INIT_SYSTEM="unknown"
            fi
            ;;
    esac
}

environment_summary() {
    step "Environment"
    ok "Distribution: ${DISTRO_NAME} (family: ${DISTRO_FAMILY})"
    ok "Init system:  ${INIT_SYSTEM}"
    case "$INIT_SYSTEM" in
        systemd)
            ok "Recommended compositor for this init: Hyprland"
            ;;
        openrc)
            ok "Recommended compositor for this init: Sway"
            ;;
    esac
    ok "Niri is also supported on both init systems."
}

check_not_root() {
    if [ "$(id -u)" -eq 0 ]; then
        fail "Do not run this script as root. Use your normal user (sudo is requested internally)."
        exit 1
    fi
}

check_environment() {
    step "Checking compatibility"

    if ! command -v pacman >/dev/null 2>&1; then
        fail "pacman was not found. This installer only supports pacman-based distributions."
        exit 1
    fi

    case "$DISTRO_FAMILY" in
        arch)
            ok "Supported distribution detected: ${DISTRO_NAME}"
            ;;
        *)
            warn "Detected system: ${DISTRO_NAME}"
            warn "This installer targets Arch Linux, Artix Linux and their derivatives."
            if ! confirm "Continue anyway on an unsupported distribution?"; then
                fail "Installation cancelled by user."
                exit 1
            fi
            ;;
    esac

    case "$INIT_SYSTEM" in
        systemd|openrc)
            ok "Supported init system: ${INIT_SYSTEM}"
            ;;
        *)
            fail "Unsupported init system: ${INIT_SYSTEM}"
            fail "Supported init systems: systemd (Arch and derivatives) and OpenRC (Artix)."
            exit 1
            ;;
    esac

    if [ "$DISTRO_ID" = "artix" ] && [ "$INIT_SYSTEM" = "systemd" ]; then
        warn "Artix with systemd is unusual; the installer will use the systemd path."
    fi
}

available_in_repos() {
    local pkg="$1"
    if ! command -v pacman >/dev/null 2>&1; then
        return 1
    fi
    pacman -Qq "$pkg" >/dev/null 2>&1 && return 0
    pacman -Ssq "^${pkg}$" >/dev/null 2>&1 && return 0
    return 1
}

select_compositor() {
    case "${COMPOSITOR:-}" in
        sway|hyprland|niri) return 0 ;;
    esac

    local default="hyprland"
    case "$INIT_SYSTEM" in
        openrc) default="sway" ;;
    esac
    case "$DISTRO_ID" in
        artix) default="sway" ;;
    esac
    for existing in "$HOME/.config/hypr/hyprland.lua" "$HOME/.config/sway/config" "$HOME/.config/niri/config.kdl"; do
        [ -f "$existing" ] || continue
        case "$existing" in
            *hyprland.lua) default="hyprland" ;;
            *sway/*) default="sway" ;;
            *niri/*) default="niri" ;;
        esac
    done

    if [ "$AUTO_INSTALL" = true ]; then
        COMPOSITOR="$default"
        ok "Compositor selected automatically: $COMPOSITOR"
        return 0
    fi

    step "Compositor"
    printf "   %b%s%b\n" "$GRAY" "All three use the same dotfiles, the same bar and the same launcher." "$RESET"
    printf "   %b%s%b\n\n" "$GRAY" "Only the session layer changes: Sway uses a text config, Hyprland uses Lua and Niri uses KDL." "$RESET"
    printf "   %b1)%b %bSway%b     %bwlroots · tiling · no animations%b\n" "$YELLOW" "$RESET" "$WHITE" "$RESET" "$GRAY" "$RESET"
    printf "   %b2)%b %bHyprland%b %bwlroots · tiling · blur and animations%b\n" "$YELLOW" "$RESET" "$WHITE" "$RESET" "$GRAY" "$RESET"
    printf "   %b3)%b %bNiri%b     %bsmithay · scrollable columns · dynamic workspaces%b\n\n" "$YELLOW" "$RESET" "$WHITE" "$RESET" "$GRAY" "$RESET"

    local reply="" attempt=0 default_reply
    case "$default" in
        sway) default_reply="1" ;;
        niri) default_reply="3" ;;
        *) default_reply="2" ;;
    esac
    while [ "$attempt" -lt 3 ]; do
        reply="$(ask "Choose compositor [1-3]" "$default_reply")"
        case "${reply//[[:space:]]/}" in
            1) COMPOSITOR="sway"; break ;;
            2) COMPOSITOR="hyprland"; break ;;
            3) COMPOSITOR="niri"; break ;;
            *) warn "Invalid option: ${reply:-<empty>}" ;;
        esac
        attempt=$((attempt + 1))
    done

    if [ -z "${COMPOSITOR:-}" ]; then
        COMPOSITOR="$default"
        warn "No valid option received; falling back to $COMPOSITOR."
    fi

    ok "Compositor: $COMPOSITOR"
}

compositor_packages() {
    case "$COMPOSITOR" in
        sway) printf '%s\n' sway swaybg ;;
        hyprland) printf '%s\n' hyprland hyprpaper ;;
        niri) printf '%s\n' niri swaybg xwayland-satellite ;;
    esac
}

validate_compositor() {
    step "Validating $COMPOSITOR"

    local pkg missing=()
    while IFS= read -r pkg; do
        [ -n "$pkg" ] || continue
        available_in_repos "$pkg" || missing+=("$pkg")
    done < <(compositor_packages)

    if [ "${#missing[@]}" -gt 0 ]; then
        warn "Not found in the configured repositories: ${missing[*]}"
        warn "They will be requested from the AUR once trizen is available."
    else
        ok "$COMPOSITOR is available in the configured repositories."
    fi

    if [ "$COMPOSITOR" != "sway" ] && [ "$INIT_SYSTEM" = "openrc" ]; then
        warn "$COMPOSITOR on OpenRC runs through elogind; it is not the upstream default."
        warn "The next checks verify PAM, seats, portals and polkit, which are the usual failures."
        if ! confirm "Continue with $COMPOSITOR on OpenRC?"; then
            fail "Installation cancelled by user."
            exit 1
        fi
    fi

    if [ "$COMPOSITOR" = "sway" ] && [ "$INIT_SYSTEM" = "systemd" ]; then
        ok "Sway on systemd is supported; logind handles seats and sessions."
    fi
}

check_requirements() {
    step "Checking requirements"

    if ! command -v sudo >/dev/null 2>&1; then
        fail "sudo is required but not installed."
        exit 1
    fi
    ok "sudo is available."

    if curl -fsS --max-time 10 -o /dev/null https://github.com 2>/dev/null; then
        ok "Internet connection available."
    else
        fail "No internet connection detected."
        exit 1
    fi

    local free_kb
    free_kb="$(df -Pk / | awk 'NR==2 { print $4 }')"
    if [ -n "$free_kb" ] && [ "$free_kb" -lt 4194304 ]; then
        warn "Less than 4 GiB free on /."
    else
        ok "Enough disk space on /."
    fi

    if [ -e /var/lib/pacman/db.lck ]; then
        if pgrep -x pacman >/dev/null 2>&1; then
            fail "pacman is running right now. Wait for it to finish and run the installer again."
            exit 1
        fi
        warn "A stale pacman lock was found."
        if confirm "Remove /var/lib/pacman/db.lck?"; then
            sudo rm -f /var/lib/pacman/db.lck
            ok "Lock removed."
        else
            fail "Cannot continue with a locked package database."
            exit 1
        fi
    else
        ok "Package database is not locked."
    fi

    local existing=()
    for dir in sway hypr niri waybar rofi kitty; do
        [ -d "$HOME/.config/$dir" ] && existing+=("$dir")
    done
    if [ "${#existing[@]}" -gt 0 ]; then
        warn "Existing configs found: ${existing[*]}"
        warn "Each configuration will offer a backup before being replaced."
    fi
}

ensure_sudo() {
    if ! sudo -v; then
        fail "sudo is required. Aborting."
        exit 1
    fi
    ( while sleep 60; do sudo -n -v >/dev/null 2>&1 || exit 0; done ) &
    SUDO_KEEPALIVE_PID="$!"
}

ensure_tools() {
    local missing=() cmd
    for cmd in git curl wget unzip; do
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done

    if [ "${#missing[@]}" -gt 0 ]; then
        info "Installing missing required tools: ${missing[*]}"
        sudo pacman -S --needed --noconfirm "${missing[@]}"
    fi

    for cmd in git curl wget unzip; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            fail "Missing required command: $cmd"
            exit 1
        fi
    done
    ok "Required tools are available."
}
