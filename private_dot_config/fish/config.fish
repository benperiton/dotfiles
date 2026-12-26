# Interactive shell only. Bash is the login shell; see ~/.bashrc.

fish_add_path --path --append $HOME/.local/bin
set -gx EDITOR nvim
set -gx VISUAL nvim
if test -S "$XDG_RUNTIME_DIR/ssh-agent.socket"
    set -gx SSH_AUTH_SOCK $XDG_RUNTIME_DIR/ssh-agent.socket
end

status is-interactive; or exit

set -g fish_greeting
# Old prompts shrink to one arrow, as Powerlevel10k did.
set -g fish_transient_prompt 1
# Ctrl+L leaves no blank line above the prompt, as typing clear does.
bind ctrl-l 'set -e __prompt_blank_line' scrollback-push repaint clear-screen

# Abbreviations expand as you type, so history holds the real command.
abbr -a ga git add
abbr -a gaa git add --all
abbr -a gcmsg git commit -m
abbr -a gd git diff
abbr -a gst git status
abbr -a gp git push
abbr -a gl git log --graph --abbrev-commit --pretty=oneline --decorate
abbr -a lg lazygit

abbr -a .. cd ..
abbr -a ... cd ../..
abbr -a .... cd ../../..
abbr -a ..... cd ../../../..

alias ls "lsd -al --group-directories-first"
alias la "lsd -a --group-directories-first"
alias ll "lsd -l --group-directories-first"
alias lt "lsd -aT --group-directories-first"
alias sl ls
alias df "df -h"
alias free "free -h"
alias mkdir "mkdir -p"
alias rm "rm -i"
alias mv "mv -i"
alias cp "cp -i"
alias top btop
alias cat "bat --style=plain"
alias grep rg
alias open xdg-open
alias vim nvim

command -q mise; and mise activate fish | source
command -q zoxide; and zoxide init fish | source
