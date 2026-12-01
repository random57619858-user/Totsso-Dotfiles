#!/usr/bin/env bash

install_optional_app() {
    local label="$1" package="$2"
    if [ -z "$package" ]; then
        ok "Skipping $label."
        return 0
    fi
    if [ "$package" = "ladybird" ]; then
        if ! command -v flatpak >/dev/null 2>&1; then
            repo_install flatpak || true
        fi
        info "Installing Ladybird (alpha) via Flatpak..."
        if flatpak install --user -y https://flatpak.ladybird.org/ladybird.flatpakref >/dev/null 2>&1; then
            ok "Ladybird (alpha) installed."
        else
            warn "Failed to install Ladybird (alpha)."
        fi
        return 0
    fi
    info "Installing $package..."
    if aur_install "$package"; then
        ok "$package installed."
    else
        warn "Failed to install $package."
    fi
}

ask_browser() {
    local selection
    selection="$(choose_one "Which browser do you want?" \
        "brave-bin (Recommended)" "ungoogled-chromium" "zen-browser-bin" "ladybird (alpha)")"
    case "$selection" in
        1) install_optional_app "browser" "brave-bin" ;;
        2) install_optional_app "browser" "ungoogled-chromium" ;;
        3) install_optional_app "browser" "zen-browser-bin" ;;
        4) install_optional_app "browser" "ladybird" ;;
        *) ok "Skipping browser." ;;
    esac
}

ask_discord() {
    local selection
    selection="$(choose_one "Which Discord client do you want?" \
        "serein-bin (Recommended)" "legcord-bin" "dissent-bin")"
    case "$selection" in
        1) install_optional_app "Discord client" "serein-bin" ;;
        2) install_optional_app "Discord client" "legcord-bin" ;;
        3) install_optional_app "Discord client" "dissent-bin" ;;
        *) ok "Skipping Discord client." ;;
    esac
}

ask_music() {
    local selection
    selection="$(choose_one "Which music streaming app do you want?" \
        "simpmusic-bin (Recommended)" "limusic-bin")"
    case "$selection" in
        1) install_optional_app "music app" "simpmusic-bin" ;;
        2) install_optional_app "music app" "limusic-bin" ;;
        *) ok "Skipping music app." ;;
    esac
}

ask_office() {
    local selection
    selection="$(choose_one "Which office suite do you want?" \
        "onlyoffice-bin (Recommended)" "openoffice-bin")"
    case "$selection" in
        1) install_optional_app "office suite" "onlyoffice-bin" ;;
        2) install_optional_app "office suite" "openoffice-bin" ;;
        *) ok "Skipping office suite." ;;
    esac
}

ask_editor() {
    local selection
    selection="$(choose_one "Which code editor do you want?" \
        "vscodium-bin (Recommended)" "lapce-git")"
    case "$selection" in
        1) install_optional_app "code editor" "vscodium-bin" ;;
        2) install_optional_app "code editor" "lapce-git" ;;
        *) ok "Skipping code editor." ;;
    esac
}

install_optional_apps() {
    step "Optional applications"

    if ! aur_available; then
        warn "No AUR helper available; optional applications are installed from the AUR."
        if ! confirm "Continue to the optional application menus anyway?"; then
            return 0
        fi
    fi

    ask_browser
    ask_discord
    ask_music
    ask_office
    ask_editor
}
