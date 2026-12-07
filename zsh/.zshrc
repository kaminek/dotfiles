#!/usr/bin/env bash
# vim:ft=sh:ts=2:sw=2:sts:et:
###############################################################################
#
#      ███████╗███████╗██╗  ██╗██████╗  ██████╗
#      ╚══███╔╝██╔════╝██║  ██║██╔══██╗██╔════╝
#        ███╔╝ ███████╗███████║██████╔╝██║
#       ███╔╝  ╚════██║██╔══██║██╔══██╗██║
#   ██╗███████╗███████║██║  ██║██║  ██║╚██████╗
#   ╚═╝╚══════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝
#
###############################################################################


#==============================================================================
#       General
#==============================================================================

# Returns whether the given command is executable or aliased.
_has() { (( $+commands[$1] || $+aliases[$1] || $+functions[$1] )) }

# Cache dir for generated init scripts / completion dump
_zcache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
[[ -d $_zcache ]] || mkdir -p $_zcache

# `eval "$(cmd ...)"` served from a cache file. Regenerated when the binary's
# resolved path changes (nix store path on upgrade) or the binary gets newer.
# usage: _cached_eval <binary name or absolute path> <command...>
_cached_eval() {
  local bin=${${commands[$1]:-$1}:A} f=$_zcache/eval-${1:t}.zsh hdr
  [[ -x $bin ]] || return 0
  shift
  [[ -r $f ]] && read -r hdr <$f
  if [[ $hdr != "# $bin" || $bin -nt $f ]]; then
    { print -r -- "# $bin"; "$@" } >|$f.$$ && mv -f $f.$$ $f || { rm -f $f.$$; return 1 }
  fi
  source $f
}

# Enviroment variables

export DEFAULT_USER=$USER
export PAGER=less

# Use custom path for tmux socket
export TMUX_TMPDIR=$HOME/.tmux

# zsh builtins, no fork ($HOSTTYPE is zsh's arch, e.g. arm64)
export HOSTNAME=$HOST

# GoLang
export GOPATH="$HOME/.go"
export GOBIN="$GOPATH/bin"

# Language env
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8

export TERMINAL="ghostty"
export VISUAL="neovide"
export EDITOR="nvim"

export GPG_KEYID=0x239BDC0C10526EC6
export SOPS_AGE_KEY_FILE=$HOME/.config/sops/age/keys.txt

# k9s
export K9S_CONFIG_DIR=~/.config/k9s
export K9S_EDITOR=nvim
# follow macOS appearance like ghostty (catppuccin frappe/latte)
k9s() {
  local skin=catppuccin-latte-transparent
  [[ $(defaults read -g AppleInterfaceStyle 2>/dev/null) == Dark ]] && skin=catppuccin-frappe-transparent
  K9S_SKIN=$skin command k9s "$@"
}

export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"

#==============================================================================
#       Configuration
#==============================================================================

# History
HISTFILE=$HOME/.zsh_history
HISTSIZE=1000000
SAVEHIST=1000000
MANPAGER='nvim +Man!'

setopt append_history
setopt extended_history
setopt hist_expire_dups_first
# ignore duplication command history list
setopt hist_ignore_dups
setopt hist_ignore_space
setopt hist_verify
setopt inc_append_history
# share command history data
setopt share_history

# use bash compatible failed globbing
setopt nonomatch

#==============================================================================
#       Functions
#==============================================================================

fpath=($HOME/.config/zsh/.zfuncs $fpath)
# Load custom function/cmd
autoload -Uz kp cw _eza

SSH_ENV="$HOME/.ssh/agent-environment"
function start_agent {
  echo "Initialising new SSH agent..."
  /usr/bin/ssh-agent | sed 's/^echo/#echo/' >"${SSH_ENV}"
  echo succeeded
  chmod 600 "${SSH_ENV}"
  . "${SSH_ENV}" >/dev/null
  /usr/bin/ssh-add
}

function gpg_restart {
  pkill gpg
  pkill pinentry
  pkill ssh-agent
  eval $(gpg-agent --daemon --enable-ssh-support)
}

#==============================================================================
#       PATH
#==============================================================================

# -U: drop duplicates, keep first occurrence
typeset -U path fpath
# gcloud sdk bin comes from nix-darwin environment.systemPath
path=(
  $GOBIN
  $path
  $HOME/.bin
  $HOME/.local/bin
  $HOME/.cargo/bin
  $HOME/.krew/bin
  $HOME/.bun/bin
  # nvim mason tool bins (pyrefly, ruff, ...) — also used by Claude Code LSP
  $HOME/.local/share/nvim/mason/bin
)
export LOCAL_PATH=$HOME/.local/bin

# homebrew first: fzf/mise/... below are looked up on PATH
_cached_eval /opt/homebrew/bin/brew /opt/homebrew/bin/brew shellenv

if _has kubectl; then
  # cache the completion (~240ms to generate); refresh when the binary changes
  _kubectl_comp=$HOME/.config/zsh/.zfuncs/_kubectl
  if [[ ! -f $_kubectl_comp || $commands[kubectl] -nt $_kubectl_comp ]]; then
    kubectl completion zsh >| $_kubectl_comp
  fi
  unset _kubectl_comp
fi

#==============================================================================
#       Key bindings
#==============================================================================

bindkey -e

#==============================================================================
#       Zsh plugins (antidote static bundle)
#==============================================================================

# antidote is only sourced when .zsh_plugins.txt changed; otherwise the
# pre-generated static bundle is sourced directly (plain `source`, no manager).
() {
  local txt=$HOME/.config/zsh/.zsh_plugins.txt bundle=$_zcache/zsh_plugins.zsh
  if [[ ! $bundle -nt $txt ]]; then
    source ${HOMEBREW_PREFIX:-/opt/homebrew}/opt/antidote/share/antidote/antidote.zsh
    antidote bundle <$txt >|$bundle
  fi
  source $bundle
}

#==============================================================================
#       Misc
#==============================================================================

# Colored man pages using less as pager
man() {
  env \
    LESS_TERMCAP_mb=$'\e[1;31m' \
    LESS_TERMCAP_md=$'\e[1;31m' \
    LESS_TERMCAP_me=$'\e[0m' \
    LESS_TERMCAP_se=$'\e[0m' \
    LESS_TERMCAP_so=$'\e[1;44;33m' \
    LESS_TERMCAP_ue=$'\e[0m' \
    LESS_TERMCAP_us=$'\e[1;32m' \
    man "$@"
}

#==============================================================================
#       Source files
#==============================================================================

# Aliases
[[ -f $HOME/.config/zsh/.aliases ]] && source $HOME/.config/zsh/.aliases

# fzf: env must be set before its init is sourced
if _has fzf; then
  export FZF_COMPLETION_TRIGGER='**'
  export FZF_COMPLETION_OPTS='--border --info=inline'
  export FZF_DEFAULT_OPTS='
  --color fg:252,bg:233,hl:67,fg+:252,bg+:235,hl+:81
  --color info:144,prompt:161,spinner:135,pointer:135,marker:118
  '
  # disable history binding (managed by atuin)
  export FZF_CTRL_R_COMMAND=""
  if _has fd; then
    export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    # - The first argument to the function ($1) is the base path to start traversal
    _fzf_compgen_path() {
      fd --hidden --follow --exclude ".git" . "$1"
    }
    # Use fd to generate the list for directory completion
    _fzf_compgen_dir() {
      fd --type d --hidden --follow --exclude ".git" . "$1"
    }
  fi
  _cached_eval fzf fzf --zsh
fi

# SSH agent: macOS already has a launchd agent (keys via UseKeychain/AddKeysToAgent)
if [[ $OSTYPE != darwin* ]]; then
  if [ -f "${SSH_ENV}" ]; then
    . "${SSH_ENV}" >/dev/null
    kill -0 $SSH_AGENT_PID 2>/dev/null || start_agent
  else
    start_agent
  fi
fi

# certs bundle
if [[ $OSTYPE == darwin* ]]; then
  export CURL_CA_BUNDLE=/etc/ssl/cert.pem
  export REQUESTS_CA_BUNDLE=/etc/ssl/cert.pem
  export SSL_CERT_FILE=/etc/ssl/cert.pem
elif [[ $OSTYPE == linux* ]]; then
  export CURL_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt
  export REQUESTS_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt
  export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
fi

# source local functions
[[ -f $HOME/.local/bin/local_functions.sh ]] \
  && source $HOME/.local/bin/local_functions.sh

# source custom env vars
[[ -f $HOME/.custom_envs ]] \
  && source $HOME/.custom_envs

#==============================================================================
#       Completion
#==============================================================================

# Full compinit (with compaudit) only when the dump is >24h old or an fpath
# dir changed; otherwise -C reuses the dump as-is. `rm -f ~/.cache/zsh/zcompdump-*` to force.
autoload -Uz compinit
() {
  local d dump=$1
  local -a stale=($dump(N.mh+24))
  for d in $fpath; [[ $d -nt $dump ]] && stale+=($d)
  if [[ ! -s $dump ]] || (( $#stale )); then
    rm -f $dump
    compinit -d $dump
    { zcompile $dump } &!
  else
    compinit -C -d $dump
  fi
} $_zcache/zcompdump-$ZSH_VERSION

# eza alias completions
compdef _eza eza
# carapace handles ls; keep _files for ll/lt/la/l aliases carapace doesn't know
compdef _files ll lt la l

# carapace-sh — must come before alias bridges below so they win
export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense' # optional
zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
# carapace needs menu select for highlight/hover + descriptions in popup
zstyle ':completion:*' menu select
zstyle ':completion:*' completer _complete
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:git-*:*' verbose yes
# bridge shims dir; carapace's init only exports it when missing at generation time
path=("${XDG_CONFIG_HOME:-$HOME/Library/Application Support}/carapace/bin" $path)
_cached_eval carapace carapace _carapace

# kubectl alias completion — after carapace so it takes precedence for `k`
compdef k=kubectl

#==============================================================================
#       Shell integrations
#==============================================================================

_cached_eval zoxide zoxide init zsh
_cached_eval atuin atuin init zsh
_cached_eval direnv direnv hook zsh

# mise: `mise activate` bakes the current $PATH into its output, so the cache is
# generated against a placeholder that is swapped back to a live "$PATH".
# Nested shells (parent already activated) use the real thing so mise can
# deactivate the inherited state first.
_mise_activate_template() {
  setopt localoptions pipefail
  env -i HOME=$HOME PATH=__MISE_PATH__ ${commands[mise]} activate zsh \
    | sed -e 's/=__MISE_PATH__$/="$PATH"/' -e "s/__MISE_PATH__'\$/'\"\$PATH\"/"
}
if [[ -n $__MISE_ORIG_PATH ]]; then
  eval "$(mise activate zsh)"
else
  _cached_eval mise _mise_activate_template
fi

_cached_eval starship starship init zsh
