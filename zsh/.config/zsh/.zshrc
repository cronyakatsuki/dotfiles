# Autostart tmux if not already in a tmux session
if [[ -x "$(command -v tmux)" && -n "${DISPLAY}" && -z "${TMUX}" && -z "${NO_TMUX_AUTOSTART}" ]]; then
    exec tmux new-session -A -s default >/dev/null 2>&1
fi

# Set the root name of the plugins files (.txt and .zsh) antidote will use.
zsh_plugins=${ZDOTDIR:-$HOME}/.zsh_plugins

# Ensure the .zsh_plugins.txt file exists so you can add plugins.
[[ -f ${zsh_plugins}.txt ]] || touch ${zsh_plugins}.txt

# Lazy-load antidote from its functions directory.
fpath=(${ZDOTDIR:-$HOME}/.antidote/functions $fpath)
autoload -Uz antidote

# Generate a new static file whenever .zsh_plugins.txt is updated.
if [[ ! ${zsh_plugins}.zsh -nt ${zsh_plugins}.txt ]]; then
  antidote bundle <${zsh_plugins}.txt >|${zsh_plugins}.zsh
fi

# Editor plugin settings
zstyle ':zephyr:plugin:editor' dot-expansion yes
zstyle ':zephyr:plugin:editor' magic-enter yes
zstyle ':zephyr:plugin:editor' accept-line-or-newline yes
zstyle ':zephyr:plugin:editor' key-bindings 'vi'
zstyle ':zephyr:plugin:editor:vicmd' cursor 'block'
zstyle ':zephyr:plugin:editor:viins' cursor 'line'
zstyle ':zephyr:plugin:editor:emacs' cursor 'underscore'

# Environment plugin settings
zstyle ':zephyr:plugin:environment' 'use-xdg-basedirs' 'yes'
zstyle ':zephyr:plugin:environment' prepath  ~/.local/bin

# History plugin settings
zstyle ':zephyr:plugin:history' 'use-xdg-basedirs' 'yes'

# Prompt plugin settings
zstyle ':zephyr:plugin:prompt' 'theme' 'starship'

# Caching for speed
zstyle ':zephyr:plugin:completion' use-cache yes
zstyle ':zephyr:plugin:prompt'     use-cache yes

# Disable color aliases so they don't conflict with mine
zstyle ':zephyr:plugin:color:alias' skip yes

# Source your static plugins file.
source ${zsh_plugins}.zsh
