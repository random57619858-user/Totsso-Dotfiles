
if status is-interactive
    set -g fish_greeting
    set -g fish_prompt_pwd_dir_length 0

    abbr -a ll 'ls -lh'
    abbr -a la 'ls -lah'
    abbr -a lt 'ls -lth --group-directories-first'
    abbr -a .. 'cd ..'
    abbr -a ... 'cd ../..'

    abbr -a gs 'git status -sb'
    abbr -a ga 'git add'
    abbr -a gc 'git commit'
    abbr -a gd 'git diff'
    abbr -a gl 'git log --oneline --graph --decorate -20'
    abbr -a gp 'git push'

    abbr -a dots 'cd ~/Totsso-Dotfiles'
    abbr -a upd 'sudo pacman -Syu'
    abbr -a themes '~/.config/totsso/scripts/themes.sh'

    command -q fastfetch; and fastfetch
end
