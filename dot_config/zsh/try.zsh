# Let try install its shell function on first use.
function try() {
  local init
  init="$(command try init)" || return
  unfunction try
  eval "$init" || return
  try "$@"
}
