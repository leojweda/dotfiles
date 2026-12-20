export BAT_CONFIG_DIR="${XDG_CONFIG_HOME}/bat"

# in your .bashrc/.zshrc/*rc
alias bathelp='bat --plain --language=help'
help() {
    "$@" --help 2>&1 | bathelp
}
