#!/usr/bin/env bash

matugen_block_for() {
    case "$1" in
        sway)
            cat <<'EOF'
[templates.sway]
input_path = "~/.config/matugen/templates/sway-colors.conf.template"
output_path = "~/.config/sway/colors.conf"

EOF
            ;;
        hyprland)
            cat <<'EOF'
[templates.hyprland]
input_path = "~/.config/matugen/templates/hyprland-colors.lua.template"
output_path = "~/.config/hypr/colors.lua"
post_hook = "hyprctl reload || true"

[templates.hyprland_conf]
input_path = "~/.config/matugen/templates/hyprland-colors.conf.template"
output_path = "~/.config/hypr/colors.conf"

EOF
            ;;
    esac
}

matugen_desktop_block() {
    local layer
    while IFS= read -r layer; do
        matugen_block_for "$layer"
    done < <(installed_layers)
}

distro_logo() {
    case "$DISTRO_ID" in
        artix) printf 'artix_small' ;;
        arch|endeavouros|manjaro|cachyos|garuda) printf 'arch_small' ;;
        *) printf 'tux' ;;
    esac
}

configure_gtk() {
    step "Applying GTK settings"
    mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
    local dir
    for dir in gtk-3.0 gtk-4.0; do
        if [ -L "$HOME/.config/$dir/gtk.css" ]; then rm -f "$HOME/.config/$dir/gtk.css"; fi
    done

    local settings='[Settings]
gtk-application-prefer-dark-theme=1
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Fluent-dark
gtk-font-name=Sans 10'

    printf '%s\n' "$settings" > "$HOME/.config/gtk-3.0/settings.ini"
    printf '%s\n' "$settings" > "$HOME/.config/gtk-4.0/settings.ini"

    if command -v gsettings >/dev/null 2>&1 && [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface icon-theme 'Fluent-dark' 2>/dev/null || true
    fi
    ok "GTK settings applied."
}

deploy_common_configs() {
    prepare_target "totsso" "$HOME/.config/totsso"
    copy_tree "$DOTFILES_DIR/totsso" "$HOME/.config/totsso" "totsso"
    copy_tree "$DOTFILES_DIR/rofi" "$HOME/.config/rofi" "rofi"
    prepare_target "matugen" "$HOME/.config/matugen"
    copy_tree "$DOTFILES_DIR/matugen/templates" "$HOME/.config/matugen/templates" "matugen"

    local block_file
    block_file="$(mktemp_tracked)/matugen-desktop.toml"
    matugen_desktop_block > "$block_file"
    render_block_template "$DOTFILES_DIR/matugen/config.toml.template" "$HOME/.config/matugen/config.toml" \
        "{{DESKTOP_TEMPLATES}}" "$block_file"

    render_template "$DOTFILES_DIR/fastfetch/config.jsonc.template" "$HOME/.config/fastfetch/config.jsonc" \
        "{{LOGO}}" "$(distro_logo)"

    prepare_target "waybar" "$HOME/.config/waybar"
    mkdir -p "$HOME/.config/waybar"
    local script
    for script in cava.sh dnd.sh net.sh temp.sh; do
        copy_file "$DOTFILES_DIR/waybar/$script" "$HOME/.config/waybar/$script" "waybar"
    done

    prepare_target "kitty" "$HOME/.config/kitty"
    prepare_target "rofi" "$HOME/.config/rofi"
    prepare_target "mako" "$HOME/.config/mako"
    prepare_target "wlogout" "$HOME/.config/wlogout"
    copy_file "$DOTFILES_DIR/wlogout/layout" "$HOME/.config/wlogout/layout" "wlogout"
    prepare_target "hypr" "$HOME/.config/hypr"
    copy_file "$DOTFILES_DIR/hypr/player.sh" "$HOME/.config/hypr/player.sh" "hypr"
}

ensure_hyprlock_colors() {
    local file="$HOME/.config/hypr/hyprlock-colors.conf"
    [ -s "$file" ] && return 0
    mkdir -p "$(dirname "$file")"
    cat > "$file" <<'EOF'
$primary = rgba(173, 199, 255, 1)
$on_primary = rgba(20, 46, 92, 1)
$secondary = rgba(190, 198, 220, 1)
$tertiary = rgba(214, 190, 236, 1)
$on_surface = rgba(226, 226, 233, 1)
$surface = rgba(18, 19, 24, 1)
$error = rgba(255, 180, 171, 1)
$on_error = rgba(105, 0, 5, 1)
EOF
    warn "Hyprlock colors were missing; a neutral fallback was written."
}

deploy_session_configs() {
    case "$COMPOSITOR" in
        sway)
            prepare_target "sway" "$HOME/.config/sway"
            copy_file "$DOTFILES_DIR/sway/config" "$HOME/.config/sway/config" "sway"
            if [ ! -f "$HOME/.config/sway/colors.conf" ]; then
                : > "$HOME/.config/sway/colors.conf"
            fi
            ;;
        hyprland)
            copy_file "$DOTFILES_DIR/hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua" "hypr"
            copy_file "$DOTFILES_DIR/hypr/hyprpaper.conf" "$HOME/.config/hypr/hyprpaper.conf" "hypr"
            ;;
    esac
}

deploy_wallpapers() {
    local img_dir="$1"

    if [ -d "$DOTFILES_DIR/wallpapers" ] && [ -n "$img_dir" ]; then
        info "Copying wallpapers..."
        mkdir -p "$img_dir"
        cp -rf "$DOTFILES_DIR/wallpapers/." "$img_dir/"
        ok "Wallpapers copied to $img_dir"
    fi
}

apply_permissions() {
    local dir
    for dir in totsso rofi waybar kitty hypr sway wlogout matugen; do
        [ -d "$HOME/.config/$dir" ] || continue
        find "$HOME/.config/$dir" -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true
    done

    case "$COMPOSITOR" in
        sway)
            if [ -f "$HOME/.config/sway/config" ]; then chmod 644 "$HOME/.config/sway/config"; fi
            ;;
        hyprland)
            if [ -f "$HOME/.config/hypr/hyprland.lua" ]; then chmod 644 "$HOME/.config/hypr/hyprland.lua"; fi
            ;;
    esac

    find "$DOTFILES_DIR" -maxdepth 3 -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true
}

write_sessions_file() {
    local state="$HOME/.config/totsso"
    mkdir -p "$state"
    {
        if [ -f "$HOME/.config/sway/config" ]; then
            printf 'sway\n'
        fi
        if [ -f "$HOME/.config/hypr/hyprland.lua" ]; then
            printf 'hyprland\n'
        fi
    } > "$state/sessions"
}

write_compositor_marker() {
    local state="$HOME/.config/totsso"
    mkdir -p "$state"
    printf '%s\n' "$COMPOSITOR" > "$state/compositor"
    write_sessions_file
}

available_themes() {
    local dir
    for dir in "$DOTFILES_DIR/totsso/themes"/*/; do
        [ -d "$dir" ] && basename "$dir"
    done
}

apply_selected_theme() {
    local theme="${THEME:-modern}" script
    script="$HOME/.config/totsso/scripts/themes.sh"

    if ! available_themes | grep -qx "$theme"; then
        warn "Theme not found: $theme. Falling back to modern."
        theme="modern"
    fi

    if [ -x "$script" ]; then
        "$script" set "$theme" --no-reload || warn "Could not apply the theme: $theme"
    else
        bash "$script" set "$theme" --no-reload || warn "Could not apply the theme: $theme"
    fi
    THEME="$theme"
    export THEME
    ok "Theme applied: $theme"
}

setup_all_dotfiles() {
    step "Deploying dotfiles"

    if command -v xdg-user-dirs-update >/dev/null 2>&1; then
        xdg-user-dirs-update >/dev/null 2>&1 || true
    fi

    local img_dir
    if command -v xdg-user-dir >/dev/null 2>&1; then
        img_dir="$(xdg-user-dir PICTURES 2>/dev/null)"
    fi
    if [ -z "${img_dir:-}" ] || [ "$img_dir" = "$HOME" ]; then
        img_dir="$HOME/Pictures"
    fi
    mkdir -p "$img_dir"

    deploy_common_configs
    deploy_session_configs
    write_compositor_marker
    apply_permissions
    apply_selected_theme
    deploy_wallpapers "$img_dir"

    apply_default_wallpaper "$img_dir"
    ensure_mako_config
    ensure_hyprlock_colors

    ok "Dotfiles deployed for $COMPOSITOR."
}
