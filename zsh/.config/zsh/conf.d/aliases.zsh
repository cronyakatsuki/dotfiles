alias fd='fd --hidden'
alias df='duf'
alias du='dust -b'
alias fpr="pacman -Qqe | fzf --multi --preview 'pacman -Q --info {}' | tr '\n' ' ' | xargs -o sudo pacman -Rnsc"

alias ls="eza -a --icons"
alias lt="eza --tree"
alias ll="ls -l"
