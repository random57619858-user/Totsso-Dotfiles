function fish_prompt --description 'Totsso prompt'
    set -l last_status $status
    set -l primary $totsso_color_primary
    set -l accent $totsso_color_accent
    set -l dim $totsso_color_dim

    test -n "$primary"; or set primary brgreen
    test -n "$accent"; or set accent bryellow
    test -n "$dim"; or set dim brblack

    printf '%s%s%s' (set_color $primary) (prompt_pwd) (set_color normal)

    set -l branch (command git symbolic-ref --quiet --short HEAD 2>/dev/null)
    test -n "$branch"; or set branch (command git rev-parse --short HEAD 2>/dev/null)
    if test -n "$branch"
        printf ' %s\uf418 %s%s' (set_color $dim) $branch (set_color normal)
    end

    if test $last_status -ne 0
        printf ' %s\uf00d %s' (set_color red) (set_color normal)
    end

    printf ' %s❯%s ' (set_color $accent) (set_color normal)
end
