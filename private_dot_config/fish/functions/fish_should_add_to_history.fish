# Defining this replaces the built-in rule, so the leading space is checked here.
function fish_should_add_to_history
    string match -qr "^\s" -- $argv; and return 1
    string match -qr "^(ls|cd|pwd|exit|history|sudo reboot|cd -|cd \.\.)\s*\$" -- $argv; and return 1
    return 0
end
