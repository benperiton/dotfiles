# Coloured blocks, laid out like the old Powerlevel10k prompt: system, folder and
# git on the left, a dotted line, then what matters now and the time on the right.
# The typed command goes on the next line. Needs a Nerd Font in the terminal.

# Join blocks given as triples: background, foreground, text.
function __prompt_left
    set -l prev
    while set -q argv[3]
        if test -n "$prev"
            if test $prev = $argv[1]
                echo -ns (set_color $argv[2]) \uE0B5
            else
                echo -ns (set_color normal) (set_color $prev --background $argv[1]) \uE0B4
            end
        end
        echo -ns (set_color normal) (set_color $argv[2] --background $argv[1]) " $argv[3] "
        set prev $argv[1]
        set -e argv[1..3]
    end
    echo -ns (set_color normal) (set_color $prev) \uE0B4 (set_color normal)
end

function __prompt_right
    set -l prev
    while set -q argv[3]
        if test "$prev" = $argv[1]
            echo -ns (set_color $argv[2]) \uE0B7
        else
            set -l behind
            test -n "$prev"; and set behind --background $prev
            echo -ns (set_color normal) (set_color $argv[1] $behind) \uE0B6
        end
        echo -ns (set_color normal) (set_color $argv[2] --background $argv[1]) " $argv[3] "
        set prev $argv[1]
        set -e argv[1..3]
    end
    echo -ns (set_color normal)
end

# The git block: +staged !changed ?new ~conflicts *stashes, and commits to pull or push.
function __prompt_git
    set -l lines (git --no-optional-locks status --porcelain=v2 --branch --show-stash 2>/dev/null)
    or return
    set -l branch (string replace -rf '^# branch.head ' '' -- $lines)
    if test "$branch" = "(detached)"
        set branch "@"(string replace -rf '^# branch.oid (.{8}).*' '$1' -- $lines)
    else if test (string length -- "$branch") -gt 32
        set branch (string sub -l 12 -- $branch)…(string sub -s -12 -- $branch)
    end
    set -l sync (string match -rg '^# branch.ab \+(\d+) -(\d+)' -- $lines)
    set -l stashes (string replace -rf '^# stash ' '' -- $lines)
    set -l conflicts (string match -r '^u ' -- $lines | count)
    set -l staged (string match -r '^[12] [^.]' -- $lines | count)
    set -l changed (string match -r '^[12] .[^.]' -- $lines | count)
    set -l new (string match -r '^\? ' -- $lines | count)

    set -l icon \uF1D3
    set -l remote (git config --get remote.origin.url 2>/dev/null)
    string match -q '*github*' -- $remote; and set icon \uF113
    string match -q '*gitlab*' -- $remote; and set icon \uF296

    set -l text "$icon "\uF126" $branch"
    set -l ahead_behind
    test "$sync[2]" -gt 0 2>/dev/null; and set ahead_behind "⇣$sync[2]"
    test "$sync[1]" -gt 0 2>/dev/null; and set ahead_behind "$ahead_behind⇡$sync[1]"
    test -n "$ahead_behind"; and set text "$text $ahead_behind"
    test -n "$stashes"; and set text "$text *$stashes"
    test $conflicts -gt 0; and set text "$text ~$conflicts"
    test $staged -gt 0; and set text "$text +$staged"
    test $changed -gt 0; and set text "$text !$changed"
    test $new -gt 0; and set text "$text ?$new"

    set -l colour green
    test (math $conflicts + $staged + $changed) -gt 0; and set colour yellow
    printf '%s\n' $colour black $text
end

# A blank line separates the prompt from a command's output, so a new terminal
# or a cleared screen does not need one.
function __prompt_spacing --on-event fish_preexec
    set -g __prompt_blank_line 1
    string match -qr '^\s*(clear|reset)\s*$' -- $argv[1]; and set -e __prompt_blank_line
end

function fish_prompt
    set -l last $status
    set -l took $CMD_DURATION
    set -l arrow (set_color 5fd700)
    test $last -ne 0; and set arrow (set_color ff0000)

    # Prompts already used are redrawn as just the arrow.
    if contains -- --final-rendering $argv
        echo -ns $arrow "❯ " (set_color normal)
        return
    end

    # The text console has no icons.
    if test "$TERM" = linux
        echo -s \n (set_color blue) (prompt_pwd --dir-length=0) (set_color normal)
        echo -ns $arrow "> " (set_color normal)
        return
    end

    set -l folder (prompt_pwd --dir-length=0)
    test (string length -V -- $folder) -gt (math "min(80, floor($COLUMNS / 2))")
    and set folder (prompt_pwd --dir-length=1)
    set -l icon \uF115
    switch $PWD
        case $HOME
            set icon \uF015
        case "$HOME/*"
            set icon \uF07C
        case /etc '/etc/*'
            set icon \uF013
    end
    test -w .; or set icon \uF023
    set -l git (__prompt_git)
    # The folder you are in stands out from the ones above it.
    set -l bold (set_color --bold eeeeee)
    set -l left white 080808 \uF30A blue e4e4e4 "$icon "(string replace -r '([^/]+)$' "$bold\$1" -- $folder) $git

    set -l right
    test $last -ne 0; and set -a right red yellow "$last ✘"
    if test "$took" -ge 3000 2>/dev/null
        set -l s (math -s0 $took / 1000)
        set -l text (math $s % 60)s
        test $s -ge 60; and set text (math -s0 $s / 60 % 60)m $text
        test $s -ge 3600; and set text (math -s0 $s / 3600)h $text
        set -a right yellow black "$text "\uF252
    end
    jobs -q; and set -a right black cyan \uF013
    set -q VIRTUAL_ENV; and set -a right blue black (path basename $VIRTUAL_ENV)" "\uE73C
    # On another machine, or as root, say which one.
    if set -q SSH_CONNECTION; or fish_is_root_user
        set -a right black yellow $USER@(prompt_hostname)
    end
    set -a right white black (date +%H:%M:%S)" "\uF017

    # In a narrow window, drop blocks from the right-hand side until it fits.
    set -l l (__prompt_left $left)
    if test (string length -V -- "$l") -ge $COLUMNS
        set l (__prompt_left blue e4e4e4 $bold(path basename -- $folder) $git)
    end
    set -l r (__prompt_right $right)
    set -l gap (math $COLUMNS - (string length -V -- "$l") - (string length -V -- "$r"))
    while test $gap -lt 1; and set -q right[1]
        set -e right[1..3]
        set r (__prompt_right $right)
        set gap (math $COLUMNS - (string length -V -- "$l") - (string length -V -- "$r"))
    end
    set -l dots
    test $gap -gt 0; and set dots (string repeat -n $gap ·)

    set -q __prompt_blank_line; and echo
    echo -s $l (set_color 444444) $dots (set_color normal) $r
    echo -ns $arrow "❯ " (set_color normal)
end
