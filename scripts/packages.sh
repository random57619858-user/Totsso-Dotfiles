#!/usr/bin/env bash

BASE_PACKAGES=(
    kitty fish rofi waybar cava nautilus nwg-look
    mako libnotify wl-clipboard grim slurp ffmpeg cliphist
    playerctl brightnessctl mpv-mpris
    imagemagick python dconf
    xdg-user-dirs xdg-desktop-portal xdg-desktop-portal-gtk
    polkit
    fastfetch noto-fonts-emoji
    git unzip base-devel wget curl
)

SWAY_PACKAGES=(
    sway swaybg xorg-xwayland
    hyprlock wlogout
)

HYPRLAND_PACKAGES=(
    hyprland hyprpaper hyprlock
    xorg-xwayland
    wlogout
)

NIRI_PACKAGES=(
    niri swaybg xwayland-satellite hyprlock
    wlogout
)

WALLPAPER_PACKAGES=(
    mpvpaper
)

audio_packages() {
    if [ "$INIT_SYSTEM" = "openrc" ]; then
        printf '%s\n' pipewire wireplumber pipewire-pulse-openrc pipewire-openrc wireplumber-openrc
    else
        printf '%s\n' pipewire wireplumber pipewire-audio pipewire-pulse
    fi
}

font_packages() {
    printf '%s\n' ttf-jetbrains-mono-nerd otf-font-awesome
}

init_packages() {
    case "$INIT_SYSTEM" in
        openrc) printf '%s\n' elogind dbus-openrc ;;
        systemd) printf '%s\n' polkit ;;
    esac
}

compositor_package_set() {
    case "$COMPOSITOR" in
        sway) printf '%s\n' "${SWAY_PACKAGES[@]}" ;;
        hyprland) printf '%s\n' "${HYPRLAND_PACKAGES[@]}" ;;
        niri) printf '%s\n' "${NIRI_PACKAGES[@]}" ;;
    esac
    if [ -n "${PORTAL_PACKAGE:-}" ]; then
        printf '%s\n' "$PORTAL_PACKAGE"
    fi
    if [ -n "${POLKIT_PACKAGE:-}" ]; then
        printf '%s\n' "$POLKIT_PACKAGE"
    fi
    if [ "${#COMPOSITOR_EXTRA_PACKAGES[@]}" -gt 0 ]; then
        printf '%s\n' "${COMPOSITOR_EXTRA_PACKAGES[@]}"
    fi
    if [ "${#WALLPAPER_PACKAGES[@]}" -gt 0 ]; then
        printf '%s\n' "${WALLPAPER_PACKAGES[@]}"
    fi
    return 0
}

repo_install() {
    local pkg
    local pending=()
    [ "$#" -gt 0 ] || return 0

    for pkg in "$@"; do
        pacman -Qq "$pkg" >/dev/null 2>&1 || pending+=("$pkg")
    done
    [ "${#pending[@]}" -gt 0 ] || return 0

    if sudo pacman -S --needed --noconfirm "${pending[@]}"; then
        return 0
    fi

    warn "Batch install failed; retrying package by package."
    local failed=()
    for pkg in "${pending[@]}"; do
        pacman -Qq "$pkg" >/dev/null 2>&1 && continue
        if ! sudo pacman -S --needed --noconfirm "$pkg"; then
            failed+=("$pkg")
        fi
    done

    if [ "${#failed[@]}" -gt 0 ]; then
        warn "Not available in the configured repositories: ${failed[*]}"
        AUR_QUEUE+=("${failed[@]}")
        return 1
    fi
    return 0
}

aur_available() {
    [ -n "${AUR_HELPER:-}" ] && command -v "$AUR_HELPER" >/dev/null 2>&1
}

aur_install() {
    local pkg
    [ "$#" -gt 0 ] || return 0

    if ! aur_available; then
        warn "No AUR helper available; skipping: $*"
        return 1
    fi

    local failed=()
    for pkg in "$@"; do
        pacman -Qq "$pkg" >/dev/null 2>&1 && continue
        info "Installing $pkg from the AUR..."
        if "$AUR_HELPER" -S --needed --noconfirm "$pkg"; then
            ok "$pkg installed."
        else
            failed+=("$pkg")
        fi
    done

    if [ "${#failed[@]}" -gt 0 ]; then
        warn "Could not install from the AUR: ${failed[*]}"
        return 1
    fi
    return 0
}

install_aur_queue() {
    [ "${#AUR_QUEUE[@]}" -gt 0 ] || return 0
    local queue=("${AUR_QUEUE[@]}")
    AUR_QUEUE=()
    aur_install "${queue[@]}"
}

prepare_multilib() {
    step "Repositories"
    if grep -q "^#\[multilib\]" /etc/pacman.conf; then
        if confirm "Enable the multilib repository (32-bit applications)?"; then
            sudo sed -i '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/s/^#//' /etc/pacman.conf
            sudo pacman -Sy
            ok "Multilib repository enabled."
        else
            warn "Multilib stays disabled. Some 32-bit applications may not work."
        fi
    else
        ok "Multilib repository is already enabled or not present."
    fi
}

update_system() {
    info "Updating the system..."
    sudo pacman -Syu --noconfirm
    ok "System updated."
}

ensure_aur_helper() {
    step "AUR helper"

    if command -v trizen >/dev/null 2>&1; then
        AUR_HELPER="trizen"
        ok "trizen is already installed."
    elif command -v yay >/dev/null 2>&1; then
        AUR_HELPER="yay"
        ok "yay is already installed."
    elif command -v paru >/dev/null 2>&1; then
        AUR_HELPER="paru"
        ok "paru is already installed."
    else
        info "Installing trizen..."
        sudo pacman -S --needed --noconfirm git base-devel || true
        local tmp
        tmp="$(mktemp_tracked)"
        if git clone https://aur.archlinux.org/trizen.git "$tmp/trizen" >/dev/null 2>&1 &&
           ( cd "$tmp/trizen" && makepkg -si --noconfirm ); then
            AUR_HELPER="trizen"
            ok "trizen installed."
        else
            warn "Could not build trizen. AUR packages will be skipped."
            AUR_HELPER=""
        fi
    fi

    if aur_available; then
        trizen_enable_sudoloop
    fi
}

install_base_packages() {
    step "Installing base packages"
    local audio=()
    while IFS= read -r line; do [ -n "$line" ] && audio+=("$line"); done < <(audio_packages)
    local fonts=() init=()
    while IFS= read -r line; do [ -n "$line" ] && fonts+=("$line"); done < <(font_packages)
    while IFS= read -r line; do [ -n "$line" ] && init+=("$line"); done < <(init_packages)

    repo_install "${BASE_PACKAGES[@]}" "${audio[@]}" "${fonts[@]}" "${init[@]}" || true
    ok "Base packages installed."
}

install_graphics_packages() {
    [ "${#GRAPHICS_PACKAGES[@]}" -gt 0 ] || return 0
    step "Installing graphics stack"
    if repo_install "${GRAPHICS_PACKAGES[@]}"; then
        ok "Graphics packages installed: ${GRAPHICS_PACKAGES[*]}"
    else
        warn "Some graphics packages could not be installed."
        note "Missing graphics packages: check ${GRAPHICS_PACKAGES[*]} manually."
    fi
}

install_compositor_packages() {
    step "Installing $COMPOSITOR"
    local pkgs=()
    while IFS= read -r line; do [ -n "$line" ] && pkgs+=("$line"); done < <(compositor_package_set)

    repo_install "${pkgs[@]}" || true
    install_aur_queue
    ok "$COMPOSITOR packages processed."

    case "$COMPOSITOR" in
        sway)
            command -v sway >/dev/null 2>&1 || warn "sway is still missing; check your mirrors and run the installer again."
            ;;
        hyprland)
            command -v Hyprland >/dev/null 2>&1 || warn "Hyprland is still missing; check your repositories or the AUR."
            ;;
        niri)
            command -v niri >/dev/null 2>&1 || warn "niri is still missing; check your repositories."
            ;;
    esac
}

configure_shell() {
    step "Shell"
    if command -v fish >/dev/null 2>&1; then
        fish -c "set -U fish_greeting" >/dev/null 2>&1 || true
        ok "Fish greeting disabled."
    else
        warn "Fish not found; skipping configuration."
    fi
}
