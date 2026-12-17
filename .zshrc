# PATH management
typeset -U path  # Keep unique entries
path=(
    "$HOME/.local/bin"
    "/usr/local/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
    "$HOME/bin"
    "$HOME/.local/share/nvim/mason/bin"
    "$HOME/.config/scripts"
    $path
)
export PATH

# ------------------------------------------------------------
# mise
# ------------------------------------------------------------
[[ -f /etc/os-release ]] && grep -q 'ubuntu' /etc/os-release && export MISE_ENV=ubuntu

# Put mise shims on PATH now so tools work from the first keystroke; the full
# `mise activate` (env vars, per-directory hooks) is deferred until after the
# first prompt is drawn -- see the zinit block below.
if (( $+commands[mise] )); then
    path=("${XDG_DATA_HOME:-$HOME/.local/share}/mise/shims" $path)
fi

# System-specific configs
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Headless Linux server over SSH: there is no desktop, so there is no
# clipboard for kiro-cli / opencode to paste images from. clip-display
# starts a private virtual display (the one clip-upload puts images on)
# and prints its name, e.g. ":99"; we point DISPLAY at it.
if [[ $OSTYPE == linux* && -n $SSH_CONNECTION && -z $DISPLAY ]] \
    && command -v clip-display >/dev/null; then
    if clip_display="$(clip-display 2>/dev/null)"; then
        export DISPLAY="$clip_display"
    fi
    unset clip_display
fi

# ------------------------------------------------------------
# Zsh Options & Environment Variables
# ------------------------------------------------------------
setopt autocd              # Type directory name to cd
setopt auto_pushd          # cd pushes old dir to stack
setopt pushd_ignore_dups   # No duplicates in dir stack
setopt complete_in_word    # Complete from cursor position
setopt glob_dots           # Include dotfiles in globs
setopt no_beep             # Disable beep
setopt interactive_comments # Allow comments in interactive shell

HISTSIZE=100000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTTIMEFORMAT="%F %T "
setopt sharehistory        # share across sessions
setopt appendhistory       # append instead of overwrite
setopt hist_ignore_space   # ignore commands starting with space
setopt hist_ignore_dups    # ignore all duplicates
setopt hist_find_no_dups   # ignore duplicates during search
setopt hist_reduce_blanks  # remove extra blanks
setopt hist_save_no_dups   # remove older duplicates when saving

# Remove slash, equals, and hyphen from WORDCHARS
WORDCHARS="${WORDCHARS//[\/=\-]/}"

# Basic environment
export EDITOR=nvim
export PAGER='bat -p'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
# export TERM=xterm-256color

export XDG_CONFIG_HOME="$HOME/.config"

# ------------------------------------------------------------
# Zinit
# ------------------------------------------------------------
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
    mkdir -p "$(dirname $ZINIT_HOME)"
    git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME" || { rm -rf "$ZINIT_HOME"; echo "Failed to clone zinit"; return 1; }
fi
source "${ZINIT_HOME}/zinit.zsh"

ZSH_AUTOSUGGEST_USE_ASYNC=true
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# --- Plugins ---
# zsh-z is tiny; we also use its deferred load to run the full mise activation
# right after the first prompt appears.
zinit ice wait lucid atload'_mise_deferred_activate'
_mise_deferred_activate() {
    unfunction _mise_deferred_activate
    (( $+commands[mise] )) || return
    path=(${path:#*/mise/shims})   # real install dirs take over from the shims
    eval "$(mise activate zsh)"
}
zinit light agkozak/zsh-z                # Fast directory jump

zinit ice wait lucid
zinit light zsh-users/zsh-completions    # Completions

# Load these with wait for faster startup
zinit ice wait lucid
zinit light zsh-users/zsh-autosuggestions

zinit ice wait lucid
zinit light Aloxaf/fzf-tab               # FZF tab completion

zinit ice wait lucid
zinit snippet OMZ::plugins/git/git.plugin.zsh

# Load syntax highlighting (deferred, should load after compdef plugins)
zinit ice wait lucid
zinit light zdharma-continuum/fast-syntax-highlighting

# Pure prompt
zinit ice compile'(pure|async).zsh' pick'async.zsh' src'pure.zsh'
zinit light sindresorhus/pure            # Prompt

# Completion init (single compinit call)
[[ ! -d "$HOME/.zsh/cache" ]] && mkdir -p "$HOME/.zsh/cache"
autoload -Uz compinit
_zcompdump="$HOME/.zsh/cache/zcompdump-${ZSH_VERSION}"
# Run the full security check (compaudit) at most once a day; otherwise trust the dump.
_fresh=( "$_zcompdump"(N.mh-24) )
if (( $#_fresh )); then
    compinit -C -d "$_zcompdump"
else
    compinit -d "$_zcompdump"
    touch "$_zcompdump"
fi
# Compile the dump so later shells load bytecode.
[[ ! -s "$_zcompdump.zwc" || "$_zcompdump" -nt "$_zcompdump.zwc" ]] && zcompile "$_zcompdump"
unset _zcompdump _fresh
zinit cdreplay -q

# ------------------------------------------------------------
# Modular Configs
# ------------------------------------------------------------
for file in ~/.config/zsh/*.zsh(N); do
    [[ -r "$file" ]] && source "$file"
done

# Completion styles
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.zsh/cache"
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath 2>/dev/null || ls -1 $realpath'
zstyle ':fzf-tab:*' fzf-flags --height=60%

# Lazy-load kubectl completion
if command -v kubectl >/dev/null 2>&1; then
    kubectl() {
        unfunction kubectl
        source <(command kubectl completion zsh)
        kubectl "$@"
    }
fi

# Keybindings
bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward

# ------------------------------------------------------------
# Aliases
# ------------------------------------------------------------
alias vi="nvim"
alias vim="nvim"
alias t="tmux attach || tmux"

#open btop if exists
if command -v btop >/dev/null 2>&1; then
    alias top="btop"
fi

# ls/eza aliases
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -lh --icons --group-directories-first'
    alias la='eza -lah --icons --group-directories-first'
    alias tree='eza --tree --icons'
else
    alias ls='ls --color'
    alias ll='ls -lh'
    alias la='ls -lah'
fi

# Docker aliases
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcl='docker compose logs -f'

# Kubernetes aliases
alias k='kubectl'
alias kgp='kubectl get pods | fzf'
alias kgs='kubectl get svc | fzf'
alias kgd='kubectl get deployments | fzf'
alias kl='kubectl logs -f'
alias kpf='kubectl port-forward'

# Hash directories for quick movement
hash -d dotfiles="$HOME/dotfiles"
hash -d vaults="$HOME/.vaults"

alias restow='stow --dir="$HOME/dotfiles" --target="$HOME" --restow .'

# Conditional aliases
command -v lazydocker >/dev/null 2>&1 && alias ld="lazydocker"
command -v bat >/dev/null 2>&1 && alias cat='bat -pp'
