#!/usr/bin/env bash

GPU_VENDOR="unknown"
SEAT_MANAGER="logind"
PORTAL_BACKEND=""
PORTAL_PACKAGE=""
POLKIT_PACKAGE=""
GRAPHICS_PACKAGES=()
COMPOSITOR_EXTRA_PACKAGES=()

detect_gpu_vendor() {
    local line=""
    if command -v lspci >/dev/null 2>&1; then
        line="$(lspci 2>/dev/null | grep -Ei 'vga compatible|3d controller|display controller' | head -n1)"
    fi

    case "$line" in
        *NVIDIA*|*nvidia*) printf 'nvidia'; return 0 ;;
        *AMD*|*Radeon*|*"Advanced Micro Devices"*) printf 'amd'; return 0 ;;
        *Intel*) printf 'intel'; return 0 ;;
    esac

    if [ -d /sys/module/nvidia ]; then printf 'nvidia'; return 0; fi
    if [ -d /sys/module/amdgpu ]; then printf 'amd'; return 0; fi
    if [ -d /sys/module/i915 ]; then printf 'intel'; return 0; fi

    local card vendor
    for card in /sys/class/drm/card*/device/vendor; do
        [ -r "$card" ] || continue
        vendor="$(cat "$card" 2>/dev/null)"
        case "$vendor" in
            0x10de) printf 'nvidia'; return 0 ;;
            0x1002) printf 'amd'; return 0 ;;
            0x8086) printf 'intel'; return 0 ;;
        esac
    done

    printf 'unknown'
}

first_available_package() {
    local pkg
    for pkg in "$@"; do
        if available_in_repos "$pkg"; then
            printf '%s' "$pkg"
            return 0
        fi
    done
    return 1
}

check_graphics_stack() {
    step "Graphics stack"
    GPU_VENDOR="$(detect_gpu_vendor)"

    if compgen -G "/dev/dri/renderD*" >/dev/null 2>&1; then
        ok "DRM render node found in /dev/dri."
    else
        warn "No /dev/dri/renderD* node found."
        note "No render node: the compositor will run without hardware acceleration."
    fi

    case "$GPU_VENDOR" in
        nvidia)
            ok "GPU detected: NVIDIA."
            if grep -qs 'nvidia_drm.modeset=1' /proc/cmdline; then
                ok "Kernel command line enables nvidia_drm.modeset."
            else
                warn "nvidia_drm.modeset=1 is not in the kernel command line."
                note "NVIDIA: add nvidia_drm.modeset=1 to the kernel parameters and reboot."
            fi
            if pacman -Qq nvidia-utils >/dev/null 2>&1; then
                ok "nvidia-utils is installed."
            else
                warn "nvidia-utils is missing."
                note "NVIDIA: install nvidia-utils plus the driver that matches your kernel (nvidia, nvidia-open-dkms or nvidia-dkms)."
            fi
            if pacman -Qq egl-wayland >/dev/null 2>&1; then
                ok "egl-wayland is installed."
            else
                note "NVIDIA: egl-wayland is recommended for Wayland sessions."
                GRAPHICS_PACKAGES+=(egl-wayland)
            fi
            ;;
        amd)
            ok "GPU detected: AMD."
            pacman -Qq vulkan-radeon >/dev/null 2>&1 || GRAPHICS_PACKAGES+=(vulkan-radeon)
            pacman -Qq libva-mesa-driver >/dev/null 2>&1 || GRAPHICS_PACKAGES+=(libva-mesa-driver)
            ;;
        intel)
            ok "GPU detected: Intel."
            pacman -Qq vulkan-intel >/dev/null 2>&1 || GRAPHICS_PACKAGES+=(vulkan-intel)
            pacman -Qq intel-media-driver >/dev/null 2>&1 || GRAPHICS_PACKAGES+=(intel-media-driver)
            ;;
        *)
            warn "GPU vendor not detected; skipping driver specific checks."
            ;;
    esac

    if pacman -Qq mesa >/dev/null 2>&1; then
        ok "Mesa is installed."
    else
        warn "Mesa is missing; it is required for OpenGL and EGL."
        GRAPHICS_PACKAGES+=(mesa)
    fi

    if [ "${#GRAPHICS_PACKAGES[@]}" -gt 0 ]; then
        note "Graphics packages queued: ${GRAPHICS_PACKAGES[*]}"
    fi
}

check_seat_stack() {
    step "Seat and session management"

    case "$INIT_SYSTEM" in
        openrc|runit|s6|dinit) SEAT_MANAGER="elogind" ;;
        *) SEAT_MANAGER="logind" ;;
    esac

    if command -v loginctl >/dev/null 2>&1; then
        if loginctl list-seats 2>/dev/null | grep -q seat0; then
            ok "seat0 is managed by logind/elogind."
        else
            warn "loginctl did not report seat0."
            note "No seat0: check that elogind/logind is running before starting the session."
        fi
    else
        warn "loginctl was not found; no logind/elogind is installed."
        note "Install elogind on OpenRC (systemd provides logind) so the compositor can open the DRM device."
    fi

    if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -d "${XDG_RUNTIME_DIR}" ]; then
        ok "XDG_RUNTIME_DIR is set: $XDG_RUNTIME_DIR"
    else
        warn "XDG_RUNTIME_DIR is not set in the current shell."
        note "XDG_RUNTIME_DIR is exported at login by elogind/logind; do not start the session from a bare root shell."
    fi

    if [ "$INIT_SYSTEM" = "openrc" ]; then
        if pacman -Qq elogind >/dev/null 2>&1; then
            ok "elogind is installed."
        else
            warn "elogind is missing; it will be installed."
        fi

        if [ -r /etc/pam.d/system-login ] && grep -qs 'pam_elogind' /etc/pam.d/system-login; then
            ok "PAM registers sessions with elogind."
        else
            warn "PAM is not registering sessions with elogind."
            note "Add 'session optional pam_elogind.so' to /etc/pam.d/system-login, otherwise Wayland cannot open the DRM device after login."
        fi

        if command -v dbus-run-session >/dev/null 2>&1; then
            ok "dbus-run-session is available."
        else
            warn "dbus-run-session is missing; the dbus package will be installed."
            note "dbus-run-session is used to start the session with a private message bus."
        fi
    fi

    if [ "$COMPOSITOR" != "sway" ] && [ "$INIT_SYSTEM" = "openrc" ]; then
        if pacman -Qq libseat >/dev/null 2>&1; then
            ok "libseat is installed and will use the elogind backend."
        fi
    fi
}

select_portal_backend() {
    step "Desktop portal"
    local pick="" other=""

    if [ "$COMPOSITOR" = "hyprland" ]; then
        if pick="$(first_available_package xdg-desktop-portal-hyprland)"; then
            PORTAL_BACKEND="hyprland"
            PORTAL_PACKAGE="$pick"
            ok "Screen sharing backend: $PORTAL_PACKAGE"
        elif pick="$(first_available_package xdg-desktop-portal-wlr)"; then
            PORTAL_BACKEND="wlr"
            PORTAL_PACKAGE="$pick"
            warn "xdg-desktop-portal-hyprland is not in the configured repositories."
            warn "Using $PORTAL_PACKAGE instead: screen sharing works, the region picker does not."
            note "Hyprland: install xdg-desktop-portal-hyprland from the AUR for the full portal."
        else
            PORTAL_BACKEND="gtk"
            PORTAL_PACKAGE="xdg-desktop-portal-gtk"
            warn "No Wayland portal backend found; falling back to the GTK portal."
            note "Screensharing needs xdg-desktop-portal-hyprland or xdg-desktop-portal-wlr."
        fi
        other="xdg-desktop-portal-wlr"
    elif [ "$COMPOSITOR" = "niri" ]; then
        if pick="$(first_available_package xdg-desktop-portal-gnome)"; then
            PORTAL_BACKEND="gnome"
            PORTAL_PACKAGE="$pick"
            ok "Screen sharing backend: $PORTAL_PACKAGE"
        elif pick="$(first_available_package xdg-desktop-portal-gtk)"; then
            PORTAL_BACKEND="gtk"
            PORTAL_PACKAGE="$pick"
            warn "xdg-desktop-portal-gnome is not available; only the GTK portal will be used."
            note "Niri: screen sharing needs xdg-desktop-portal-gnome."
        else
            PORTAL_BACKEND="gtk"
            PORTAL_PACKAGE="xdg-desktop-portal-gtk"
            warn "No portal backend found for Niri; install xdg-desktop-portal-gnome."
        fi
        other="xdg-desktop-portal-wlr"
    else
        if pick="$(first_available_package xdg-desktop-portal-wlr)"; then
            PORTAL_BACKEND="wlr"
            PORTAL_PACKAGE="$pick"
            ok "Screen sharing backend: $PORTAL_PACKAGE"
        elif pick="$(first_available_package xdg-desktop-portal-gtk)"; then
            PORTAL_BACKEND="gtk"
            PORTAL_PACKAGE="$pick"
            warn "xdg-desktop-portal-wlr is not available; only the GTK portal will be used."
            note "Sway: screensharing needs xdg-desktop-portal-wlr."
        fi
        other="xdg-desktop-portal-hyprland"
    fi

    if [ -n "$other" ] && pacman -Qq "$other" >/dev/null 2>&1; then
        warn "$other is also installed; both portals stay registered but the session picks its own."
        note "Both portal backends installed: harmless, each session selects the right one."
    fi

    if [ -n "$PORTAL_PACKAGE" ] && pacman -Qq "$PORTAL_PACKAGE" >/dev/null 2>&1; then
        ok "$PORTAL_PACKAGE is already installed."
    fi
}

select_polkit_agent() {
    step "Authentication agent"
    local pick=""

    if [ "$COMPOSITOR" = "hyprland" ]; then
        pick="$(first_available_package hyprpolkitagent polkit-kde-agent polkit-gnome lxqt-policykit)" || pick=""
    else
        pick="$(first_available_package polkit-kde-agent polkit-gnome lxqt-policykit hyprpolkitagent)" || pick=""
    fi

    if [ -n "$pick" ]; then
        POLKIT_PACKAGE="$pick"
        ok "Polkit agent: $POLKIT_PACKAGE"
    else
        warn "No polkit agent found in the repositories."
        note "Install hyprpolkitagent, polkit-kde-agent or polkit-gnome to get authentication dialogs."
    fi

    if ! pacman -Qq polkit >/dev/null 2>&1; then
        note "polkit is missing; it will be installed as a base dependency."
    fi
}

check_compositor_extras() {
    case "$COMPOSITOR" in
        hyprland)
            pacman -Qq qt6-wayland >/dev/null 2>&1 || COMPOSITOR_EXTRA_PACKAGES+=(qt6-wayland)
            pacman -Qq qt5-wayland >/dev/null 2>&1 || COMPOSITOR_EXTRA_PACKAGES+=(qt5-wayland)
            if pacman -Qq hyprland-qtutils >/dev/null 2>&1; then
                ok "hyprland-qtutils is installed."
            else
                note "Optional: hyprland-qtutils (AUR) enables Hyprland's own dialogs and the portal picker."
            fi
            ;;
        sway)
            if pacman -Qq hyprlock >/dev/null 2>&1; then
                ok "hyprlock is installed."
            else
                COMPOSITOR_EXTRA_PACKAGES+=(hyprlock)
            fi
            ;;
        niri)
            if pacman -Qq xwayland-satellite >/dev/null 2>&1; then
                ok "XWayland is provided by xwayland-satellite."
            else
                note "Niri: xwayland-satellite (installed with the session) is needed for X11 apps."
            fi
            if pacman -Qq hyprlock >/dev/null 2>&1; then
                ok "hyprlock is installed."
            else
                COMPOSITOR_EXTRA_PACKAGES+=(hyprlock)
            fi
            ;;
    esac
}

report_existing_sessions() {
    local found=()

    [ -f "$HOME/.config/sway/config" ] && found+=(sway)
    [ -f "$HOME/.config/hypr/hyprland.lua" ] && found+=(hyprland)
    [ -f "$HOME/.config/niri/config.kdl" ] && found+=(niri)
    [ "${#found[@]}" -gt 0 ] || return 0

    step "Existing setup"

    if [ "${#found[@]}" -gt 1 ]; then
        info "Multiple sessions are configured on this machine (${found[*]})."
        ok "They coexist: the bar, launcher, notifications, themes and scripts are shared."
        ok "Each session keeps its own files: ~/.config/sway, ~/.config/hypr and ~/.config/niri."
    else
        ok "Session already installed: ${found[*]}"
    fi

    if printf '%s\n' "${found[@]}" | grep -qx "$COMPOSITOR"; then
        ok "Reinstalling $COMPOSITOR: its configuration is refreshed and backed up first."
    else
        warn "Adding $COMPOSITOR alongside ${found[*]}."
        warn "All sessions will work; the autostart entry will point to $COMPOSITOR."
        note "Installed sessions: ${found[*]} and $COMPOSITOR. Switch by re-running with --sway, --hyprland or --niri."
    fi
}

check_stack_summary() {
    step "Stack summary"
    ok "GPU:      $GPU_VENDOR"
    ok "Seat:     $SEAT_MANAGER"
    ok "Portal:   ${PORTAL_BACKEND:-none}${PORTAL_PACKAGE:+ ($PORTAL_PACKAGE)}"
    ok "Polkit:   ${POLKIT_PACKAGE:-none}"
    if [ "${#COMPOSITOR_EXTRA_PACKAGES[@]}" -gt 0 ]; then
        ok "Extras:   ${COMPOSITOR_EXTRA_PACKAGES[*]}"
    fi
}
