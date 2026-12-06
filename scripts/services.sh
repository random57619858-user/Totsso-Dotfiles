#!/usr/bin/env bash

write_openrc_user_unit() {
    local name="$1" description="$2" command="$3" depend="$4"
    local dir="$HOME/.config/rc/init.d"
    local file="$dir/$name"

    [ -e "$file" ] && return 0

    {
        printf '#!/usr/bin/openrc-run\n'
        printf 'supervisor="supervise-daemon"\n'
        printf 'description="%s"\n' "$description"
        printf 'command="%s"\n' "$command"
        [ -n "$depend" ] && printf 'depend() { %s; }\n' "$depend"
    } > "$file"
    chmod +x "$file"
}

services_audio() {
    step "Audio services"

    case "$INIT_SYSTEM" in
        systemd)
            if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
                export XDG_RUNTIME_DIR="/run/user/$(id -u)"
            fi
            if [ -d "$XDG_RUNTIME_DIR" ]; then
                systemctl --user enable --now pipewire.socket || warn "Could not enable pipewire.socket"
                systemctl --user enable --now pipewire-pulse.socket || warn "Could not enable pipewire-pulse.socket"
                systemctl --user enable --now wireplumber.service || warn "Could not enable wireplumber.service"
                ok "PipeWire enabled for the user session."
            else
                warn "No user session bus available. Enable PipeWire manually after login:"
                warn "  systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service"
            fi
            ;;
        openrc)
            mkdir -p "$HOME/.config/rc/init.d"
            write_openrc_user_unit pipewire \
                "Low-latency audio/video router and processor" \
                "/usr/bin/pipewire" ""
            write_openrc_user_unit pipewire-pulse \
                "PipeWire PulseAudio replacement" \
                "/usr/bin/pipewire-pulse" "need pipewire"
            write_openrc_user_unit wireplumber \
                "PipeWire session manager" \
                "/usr/bin/wireplumber" "need pipewire; after pipewire-pulse"
            chmod +x "$HOME/.config/rc/init.d/"* 2>/dev/null || true

            sudo rc-update add dbus default >/dev/null 2>&1 || true
            sudo rc-service dbus start >/dev/null 2>&1 || true

            for unit in pipewire pipewire-pulse wireplumber; do
                rc-update --user add "$unit" default 2>/dev/null ||
                    rc-update -U add "$unit" default 2>/dev/null ||
                    warn "Could not add $unit to the user runlevel."
            done

            sudo rc-update add elogind boot >/dev/null 2>&1 || true
            sudo rc-service elogind start >/dev/null 2>&1 || true
            ok "PipeWire user services registered with OpenRC."
            ;;
    esac
}

AUTOSTART_BEGIN="# >>> totsso session >>>"
AUTOSTART_END="# <<< totsso session <<<"

strip_session_autostart() {
    local profile="$1" tmp
    [ -f "$profile" ] || return 0
    tmp="$(mktemp_tracked)/autostart"
    awk -v begin="$AUTOSTART_BEGIN" -v end="$AUTOSTART_END" '
        $0 == begin { marked = 1; next }
        $0 == end { marked = 0; next }
        marked { next }
        /\[ -z "\$\{WAYLAND_DISPLAY\}" \]/ { legacy = 1; next }
        legacy { if ($0 ~ /^fi[[:space:]]*$/) legacy = 0; next }
        { print }
    ' "$profile" > "$tmp" || return 0
    mv -f "$tmp" "$profile"
}

write_session_autostart() {
    local profile="$1" cmd="$2" desktop
    case "$COMPOSITOR" in
        hyprland) desktop="Hyprland" ;;
        niri) desktop="niri" ;;
        *) desktop="sway" ;;
    esac

    strip_session_autostart "$profile"
    {
        printf '\n%s\n' "$AUTOSTART_BEGIN"
        printf 'if [ -z "${WAYLAND_DISPLAY}" ] && [ "${XDG_VTNR:-0}" -eq 1 ]; then\n'
        printf '    export XDG_SESSION_TYPE=wayland\n'
        printf '    export XDG_CURRENT_DESKTOP=%s\n' "$desktop"
        printf '    exec %s\n' "$cmd"
        printf 'fi\n'
        printf '%s\n' "$AUTOSTART_END"
    } >> "$profile"
}

autostart_command() {
    session_command
}

services_session() {
    step "Session services"

    case "$INIT_SYSTEM" in
        openrc)
            if rc-update show boot 2>/dev/null | grep -q elogind; then
                ok "elogind is enabled at boot."
            else
                sudo rc-update add elogind boot >/dev/null 2>&1 && ok "elogind enabled at boot." ||
                    warn "Could not enable elogind at boot."
            fi

            if rc-service elogind status >/dev/null 2>&1; then
                ok "elogind is running."
            else
                sudo rc-service elogind start >/dev/null 2>&1 && ok "elogind started." ||
                    warn "Could not start elogind; the session may fail to open the DRM device."
            fi

            if rc-service dbus status >/dev/null 2>&1; then
                ok "D-Bus is running."
            else
                warn "D-Bus is not running."
                note "Start D-Bus before logging in: sudo rc-service dbus start."
            fi

            if command -v loginctl >/dev/null 2>&1 && loginctl list-seats 2>/dev/null | grep -q seat0; then
                ok "seat0 is active."
            else
                warn "seat0 is not active yet; it appears after elogind is running and you log in again."
            fi
            ;;
        systemd)
            if systemctl is-active --quiet polkit.service 2>/dev/null; then
                ok "polkit is running."
            else
                sudo systemctl enable --now polkit.service >/dev/null 2>&1 ||
                    warn "polkit is not running; authentication dialogs may not appear."
            fi
            ;;
    esac
}

configure_autostart() {
    step "Session startup"

    case "$INIT_SYSTEM" in
        systemd)
            local enabled_dm=""
            for dm in gdm sddm lightdm ly greetd; do
                systemctl is-enabled "$dm" >/dev/null 2>&1 && enabled_dm="$dm" && break
            done

            if [ -n "$enabled_dm" ]; then
                warn "Display manager already enabled: $enabled_dm. Leaving it untouched."
                return 0
            fi

            if confirm "Install and enable GDM as the login screen?"; then
                repo_install gdm || true
                if systemctl cat gdm.service >/dev/null 2>&1; then
                    sudo systemctl enable gdm.service >/dev/null 2>&1 && ok "GDM enabled."
                else
                    warn "GDM could not be installed; start the session with: $(autostart_command)"
                fi
            else
                warn "Skipped. Start the session manually with: $(autostart_command)"
            fi
            ;;
        openrc)
            local profile="$HOME/.bash_profile" cmd current
            [ -f "$profile" ] || profile="$HOME/.profile"
            cmd="$(autostart_command)"

            current=""
            if [ -f "$profile" ]; then
                current="$(sed -n "/^${AUTOSTART_BEGIN}\$/,/^${AUTOSTART_END}\$/p" "$profile" 2>/dev/null | sed -n 's/^[[:space:]]*exec //p')" || current=""
            fi
            if [ "$current" = "$cmd" ]; then
                write_session_autostart "$profile" "$cmd"
                ok "Autostart already points to $COMPOSITOR in $profile."
                return 0
            fi

            if [ -n "$current" ]; then
                info "Autostart currently launches: $current"
            fi

            if confirm "Start $COMPOSITOR automatically on tty1 after login?"; then
                write_session_autostart "$profile" "$cmd"
                ok "Autostart configured in $profile."
            else
                warn "Autostart skipped. Start the session with: $cmd"
            fi
            ;;
    esac
}

install_printer_support() {
    step "Printer support"
    if ! confirm "Install printer support (CUPS + network discovery)?"; then
        ok "Skipping printer support."
        return 0
    fi

    case "$INIT_SYSTEM" in
        systemd)
            repo_install cups cups-pdf cups-browsed avahi nss-mdns \
                gutenprint foomatic-db foomatic-db-ppds system-config-printer || true

            if ! grep -q "mdns_minimal" /etc/nsswitch.conf; then
                if confirm "Enable .local hostname resolution in /etc/nsswitch.conf?"; then
                    sudo cp /etc/nsswitch.conf "/etc/nsswitch.conf.bak.$(date +%s)"
                    sudo sed -i 's/^hosts:.*/hosts: mymachines mdns_minimal [NOTFOUND=return] resolve [!UNAVAIL=return] files myhostname dns/' /etc/nsswitch.conf
                    ok "nsswitch.conf updated. A backup was saved."
                else
                    warn "Skipped. Network printer discovery may not work."
                fi
            else
                ok "mDNS resolution already configured."
            fi

            if [ -f /etc/cups/cups-browsed.conf ] && ! grep -q '^BrowseRemoteProtocols' /etc/cups/cups-browsed.conf; then
                echo 'BrowseRemoteProtocols dnssd' | sudo tee -a /etc/cups/cups-browsed.conf >/dev/null
            fi

            sudo systemctl enable --now cups.service avahi-daemon.service cups-browsed.service || true
            sudo cupsctl WebInterface=yes >/dev/null 2>&1 || true
            ;;
        openrc)
            repo_install cups cups-pdf avahi nss-mdns gutenprint \
                foomatic-db foomatic-db-ppds system-config-printer \
                cups-openrc avahi-openrc || true

            sudo rc-update add cupsd default >/dev/null 2>&1 || true
            sudo rc-update add avahi-daemon default >/dev/null 2>&1 || true
            sudo rc-service cupsd start >/dev/null 2>&1 || true
            sudo rc-service avahi-daemon start >/dev/null 2>&1 || true
            ;;
    esac

    ok "Printer support ready."
}

install_flatpak() {
    step "Flatpak"
    if ! confirm "Install Flatpak and enable Flathub?"; then
        ok "Skipping Flatpak."
        return 0
    fi
    repo_install flatpak || true
    if command -v flatpak >/dev/null 2>&1; then
        flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo >/dev/null 2>&1 || true
        ok "Flatpak and Flathub configured."
    else
        warn "Flatpak is not available on this system."
    fi
}

services_portal_reload() {
    local backend=""
    case "${PORTAL_BACKEND:-}" in
        hyprland) backend="xdg-desktop-portal-hyprland" ;;
        wlr) backend="xdg-desktop-portal-wlr" ;;
        gnome) backend="xdg-desktop-portal-gnome" ;;
    esac

    if [ "$INIT_SYSTEM" = "systemd" ]; then
        systemctl --user restart xdg-desktop-portal >/dev/null 2>&1 || true
        if [ -n "$backend" ]; then
            systemctl --user restart "$backend" >/dev/null 2>&1 || true
        fi
    else
        pkill -x xdg-desktop-portal >/dev/null 2>&1 || true
        if [ -n "$backend" ]; then
            pkill -f "$backend" >/dev/null 2>&1 || true
        fi
    fi
    ok "Desktop portal reloaded."
}
