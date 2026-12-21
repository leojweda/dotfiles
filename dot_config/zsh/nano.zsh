# GNU nano honours a later --rcfile or --ignorercfiles supplied by the caller.
function nano() {
  local light="$XDG_CONFIG_HOME/nano/nanorc.light"
  # The macOS system nano is Pico and does not support --rcfile.
  if [[ $APPEARANCE == light && -r $light &&
        ! ( $OSTYPE == darwin* && $commands[nano] == /usr/bin/nano ) ]]; then
    command nano --rcfile="$light" "$@"
  else
    command nano "$@"
  fi
}
