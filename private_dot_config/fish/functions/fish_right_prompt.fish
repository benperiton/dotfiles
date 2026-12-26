function fish_right_prompt
    set -l last $status
    contains -- --final-rendering $argv; and return

    set -l parts
    test $last -ne 0; and set -a parts (set_color red)"exit $last"
    if test "$CMD_DURATION" -ge 3000 2>/dev/null
        set -a parts (set_color yellow)(math -s0 $CMD_DURATION / 1000)s
    end
    jobs -q; and set -a parts (set_color cyan)(jobs -p | count)" jobs"
    set -q VIRTUAL_ENV; and set -a parts (set_color magenta)(path basename $VIRTUAL_ENV)
    set -a parts (set_color brblack)(date +%H:%M:%S)
    echo -ns (string join "  " $parts) (set_color normal)
end
