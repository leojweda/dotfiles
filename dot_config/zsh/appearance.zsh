# Load after the highlighting plugins and before Oh My Posh wraps zle-line-init.
autoload -Uz add-zsh-hook add-zle-hook-widget

# Each shell starts in auto mode. Only the effective colour is exported.
typeset -g +x APPEARANCE_MODE=auto
typeset -gx APPEARANCE=''
typeset -g _appearance_terminal=''
typeset -gi _appearance_next_check=0

function _apply_appearance() {
  [[ $APPEARANCE == "$1" ]] && return 0
  APPEARANCE=$1

  local comment=240 colors
  [[ $APPEARANCE == light ]] && comment=245
  ZSH_HIGHLIGHT_STYLES[comment]="fg=$comment"
  export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=$comment"

  if (( $+commands[vivid] )) &&
      colors=$(vivid generate "solarized-$APPEARANCE" 2>/dev/null) && [[ -n $colors ]]; then
    export LS_COLORS="$colors"
    # set list-colors to enable filename colorizing
    zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
  fi
  return 0
}

function update_appearance() {
  if [[ $APPEARANCE_MODE != auto ]]; then
    _apply_appearance "$APPEARANCE_MODE"
  elif [[ -n $_appearance_terminal ]]; then
    _apply_appearance "$_appearance_terminal"
  elif [[ $OSTYPE == darwin* ]]; then
    # macOS fallback for terminals that don't report their own appearance.
    (( SECONDS >= _appearance_next_check )) || return 0
    _appearance_next_check=$(( SECONDS + 5 ))
    if [[ $(defaults read -g AppleInterfaceStyle 2>/dev/null) == Dark ]]; then
      _apply_appearance dark
    else
      _apply_appearance light
    fi
  else
    _apply_appearance dark
  fi
}

function set_light_appearance() {
  APPEARANCE_MODE=light
  update_appearance
}

function set_dark_appearance() {
  APPEARANCE_MODE=dark
  update_appearance
}

function set_auto_appearance() {
  APPEARANCE_MODE=auto
  _appearance_next_check=0
  update_appearance
}

# Subscribe to colour-scheme reports (mode 2031) only in the line editor.
# Query the current theme (996) in case it changed during a command.
function _appearance_line_init() {
  [[ $CONTEXT == start ]] && print -rn -- $'\e[?2031h\e[?996n'
  return 0
}

function _appearance_line_finish() {
  print -rn -- $'\e[?2031l'
}

function _appearance_report() {
  if [[ $KEYS == $'\e[?997;1n' ]]; then
    _appearance_terminal=dark
  else
    _appearance_terminal=light
  fi
  [[ $APPEARANCE_MODE == auto && $APPEARANCE != $_appearance_terminal ]] || return 0
  update_appearance

  # Only the right prompt uses the dynamic palette in base.json. Repaint it
  # without rerunning precmd or changing the last command's status or duration.
  local right
  if (( $+functions[_omp_get_prompt] )) && right=$(_omp_get_prompt right); then
    RPROMPT=$right
  fi
  zle .reset-prompt
}

update_appearance
if [[ $OSTYPE == darwin* ]]; then
  add-zsh-hook precmd update_appearance
fi

# VS Code can have its own theme. On macOS, Ghostty follows the system.
if [[ -o interactive && -t 0 && -t 1 && $TERM != dumb ]] &&
   [[ $TERM_PROGRAM == vscode || $CODESPACES == true ||
      ( $OSTYPE != darwin* && ( $TERM_PROGRAM == ghostty || $TERM == (xterm-ghostty|xterm-kitty) ) ) ]]; then
  zle -N _appearance_report
  bindkey $'\e[?997;1n' _appearance_report
  bindkey $'\e[?997;2n' _appearance_report
  add-zle-hook-widget line-init _appearance_line_init
  add-zle-hook-widget line-finish _appearance_line_finish
fi
