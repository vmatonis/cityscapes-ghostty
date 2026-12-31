# Always expose the command. Launch one helper per local Ghostty terminal.
cityscapes() {
  "$HOME/.config/cityscapes/cityscapes" "$@"
}

[[ -o interactive && -t 0 && -t 1 && -n $TTY && $TERM_PROGRAM == ghostty &&
   -z $SSH_CONNECTION && -z $TMUX && -z $STY &&
   ${CITYSCAPES_SKY_TTY-} != "$TTY" ]] || return 0

() {
  emulate -L zsh
  unsetopt bgnice
  local helper="$HOME/.config/cityscapes/cityscapes-sky.pl"
  [[ -r $helper && -x /usr/bin/perl ]] || return 0
  export CITYSCAPES_SKY_TTY="$TTY"
  /usr/bin/perl "$helper" </dev/null >"$TTY" 2>/dev/null &!
}
