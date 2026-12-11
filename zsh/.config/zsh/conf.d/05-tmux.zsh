# 05-tmux.zsh — Tmux autostart
# start/reuse a session in graphical sessions (NO_TMUX_AUTOSTART=1 disables)

if [[ -x "$(command -v tmux)" && -n "${DISPLAY}" && -z "${TMUX}" && -z "${NO_TMUX_AUTOSTART}" ]]; then
    exec tmux new-session -A -s default >/dev/null 2>&1
fi
