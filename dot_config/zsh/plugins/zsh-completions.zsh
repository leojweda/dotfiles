zinit light zsh-users/zsh-completions

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu no

# Must be loaded after zsh-completions.
autoload -Uz compinit

[[ -d "$XDG_CACHE_HOME/zsh" ]] || mkdir -p -m 700 "$XDG_CACHE_HOME/zsh"
compinit -i -d "$XDG_CACHE_HOME/zsh/zcompcache"
