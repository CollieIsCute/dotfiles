function manp --description 'Browse and view man pages with fzf'
    command -q fzf
    or begin
        echo "manp: fzf is required" >&2
        return 1
    end

    set -l cmd (path filter -fx $PATH/* | path basename | sort -u | fzf --cycle)
    test -n "$cmd" || return

    man $cmd 2>/dev/null
    or command -q tldr && tldr $cmd
end
