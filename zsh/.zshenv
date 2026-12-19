# ---- Editor variables ----
export EDITOR="nvim"
export VISUAL="nvim"

# ---- Home-manager session vars (Nix) ----
[[ -f "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]] &&
  source "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"

# ---- Application-specific data/cache dirs ----
export NPM_CONFIG_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/npm"
export CUDA_CACHE_PATH="${XDG_CACHE_HOME:-$HOME/.cache}/NVIDIA/ComputeCache"
export GOMODCACHE="${XDG_CACHE_HOME:-$HOME/.cache}/go/mod"
export GOPATH="${XDG_DATA_HOME:-$HOME/.local/share}/go"
export GNUPGHOME="${XDG_DATA_HOME:-$HOME/.local/share}/gnupg"
export RUSTUP_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/rustup"
export CARGO_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/cargo"

# ---- ripgrep defaults (loaded from file, not auto-discovered) ----
# rg only reads a config when RIPGREP_CONFIG_PATH points at one
export RIPGREP_CONFIG_PATH="${XDG_CONFIG_HOME:-$HOME/.config}/ripgrep/rg.conf"

# ---- Set zsh dir to a .config one ----
export ZDOTDIR="$HOME/.config/zsh"
