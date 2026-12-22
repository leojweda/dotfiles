export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_ENV_HINTS=
export HOMEBREW_BUNDLE_FILE="$XDG_CONFIG_HOME/homebrew/Brewfile"

# Linux and non-login shells may not have inherited Homebrew's environment.
if [[ -z $HOMEBREW_PREFIX || -z $HOMEBREW_REPOSITORY ]] || ! command -v brew >/dev/null; then
  source "$ZDOTDIR/homebrew-shellenv.zsh"
fi

[[ -n $HOMEBREW_PREFIX && -n $HOMEBREW_REPOSITORY ]] || return 0

# Keep Rustup and Homebrew ahead of paths added by Zinit.
path=("$HOMEBREW_PREFIX/opt/rustup/bin" "$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin" $path)
fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)

# Homebrew Command Not Found
HOMEBREW_COMMAND_NOT_FOUND_HANDLER="$HOMEBREW_REPOSITORY/Library/Homebrew/command-not-found/handler.sh"
if [[ -f "$HOMEBREW_COMMAND_NOT_FOUND_HANDLER" ]]; then
  source "$HOMEBREW_COMMAND_NOT_FOUND_HANDLER"
fi
