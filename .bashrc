#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
~/.config/fastfetch/startup.sh

# Dynamic Prompt based on Light/Dark Theme
THEME=$(cat ~/.config/themes/active 2>/dev/null)
if [ "$THEME" = "light" ]; then
    # Dark Magenta (ANSI color 35)
    PS1="\[\e[1;35m\][\u@\h \w]\$ \[\e[0m\]"
else
    # Cyan (ANSI color 36)
    PS1="\[\e[1;36m\][\u@\h \w]\$ \[\e[0m\]"
fi
alias fastfetch='~/.config/fastfetch/startup.sh'
