#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
~/.config/fastfetch/startup.sh
PS1="\[\e[1;33m\][\u@\h \w]\$ \[\e[0m\]"
