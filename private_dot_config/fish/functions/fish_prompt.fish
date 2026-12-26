function fish_prompt
    set -l last $status
    set -l arrow (set_color green)
    test $last -ne 0; and set arrow (set_color red)

    # Prompts already used are redrawn as just the arrow.
    if not contains -- --final-rendering $argv
        echo
        # On another machine, say which one.
        if set -q SSH_CONNECTION
            echo -ns (set_color --bold yellow) (prompt_hostname) " " (set_color normal)
        end
        echo -s (set_color --bold blue) (prompt_pwd --full-length-dirs 3) (set_color normal) (fish_vcs_prompt)
    end
    echo -ns $arrow "❯ " (set_color normal)
end
