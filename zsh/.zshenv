# ---- Editor variables ----
export EDITOR="nvim"
export VISUAL="nvim"

# ---- Home-manager session vars (Nix) ----
[[ -f "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]] &&
  source "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"

# ---- Application-specific data/cache dirs ----
export SECOND_BRAIN="$HOME/Documents/sb"
export NPM_CONFIG_CACHE="${XDG_CACHE_HOME}/npm"
export CUDA_CACHE_PATH="${XDG_CACHE_HOME}/NVIDIA/ComputeCache"
export GOMODCACHE="${XDG_CACHE_HOME}/go/mod"
export GOPATH="${XDG_DATA_HOME}/go"
export GNUPGHOME="${XDG_DATA_HOME}/gnupg"
export RUSTUP_HOME="${XDG_DATA_HOME}/rustup"
export CARGO_HOME="${XDG_DATA_HOME}/cargo"
export ATUIN_DATA_DIR="${XDG_DATA_HOME}/atuin"

# ---- ripgrep defaults (loaded from file, not auto-discovered) ----
# rg only reads a config when RIPGREP_CONFIG_PATH points at one
export RIPGREP_CONFIG_PATH="${XDG_CONFIG_HOME}/ripgrep/rg.conf"

# ---- Set zsh dir to a .config one ----
export ZDOTDIR="$HOME/.config/zsh"

# ---- Set default opts for fzf
export FZF_DEFAULT_OPTS_FILE="$HOME/.config/fzf/default-opts"
