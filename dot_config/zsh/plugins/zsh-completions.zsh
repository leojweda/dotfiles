zinit light zsh-users/zsh-completions

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu no

[[ -d "$XDG_CACHE_HOME/zsh" ]] || mkdir -p -m 700 "$XDG_CACHE_HOME/zsh"

# Prefer supplied completions. Recheck older files once per CLI upgrade.
function _setup_cli_completion() {
  local tool=$1 supplied=$2 executable=$commands[$1]
  local dir="$XDG_CACHE_HOME/zsh/$tool"
  local cached="$dir/_$tool" tmp

  if [[ -r $supplied && -s $supplied ]]; then
    fpath=("${supplied:h}" $fpath)
    [[ ! $executable -nt $supplied || $dir/.verified -nt $executable ]] && return 0
  fi

  # Keep the last working fallback until a replacement is ready.
  if [[ -x $executable && ( ! -s $cached || $executable -nt $cached ) ]]; then
    mkdir -p -m 700 "$dir" || return
    tmp=$(mktemp "$dir/.tmp.XXXXXXXX") || return
    if "$executable" completion zsh >| "$tmp" 2>/dev/null &&
       [[ $(head -n 1 "$tmp") == "#compdef $tool" ]] && zsh -fn "$tmp" 2>/dev/null; then
      if cmp -s "$tmp" "$supplied"; then
        # Remember the match without touching the vendor's file.
        : >| "$dir/.verified"
        rm -f "$tmp"
        return 0
      fi
      mv -f "$tmp" "$cached"
    fi
    [[ ! -e $tmp ]] || rm -f "$tmp"
  fi

  [[ -s $cached ]] && fpath=("$dir" $fpath)
}

_setup_cli_completion mise "$HOMEBREW_PREFIX/share/zsh/site-functions/_mise"
[[ -f /.dockerenv ]] || _setup_cli_completion docker "$HOME/.docker/completions/_docker"
unfunction _setup_cli_completion

# Must be loaded after zsh-completions.
autoload -Uz compinit
compinit -i -d "$XDG_CACHE_HOME/zsh/zcompcache"
