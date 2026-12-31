# Always expose the command. Launch one helper per local Ghostty terminal.
cityscapes() {
  "$HOME/.config/cityscapes/cityscapes" "$@"
}

[[ -o interactive && -t 0 && -t 1 && -n $TTY && ${TERM_PROGRAM-} == ghostty &&
   -z ${SSH_CONNECTION-} && -z ${TMUX-} && -z ${STY-} ]] || return 0

# Arm once for an executed command. Empty prompts and prompt redraws must
# never reuse the status of the previous command. No command text is saved.
autoload -Uz add-zsh-hook
_cityscapes_preexec() {
  typeset -g _cityscapes_pending=1
}
_cityscapes_precmd() {
  local previous=$?
  [[ -n ${_cityscapes_pending-} ]] || return 0
  unset _cityscapes_pending
  (( previous != 0 )) || return 0
  local root="$HOME/.config/cityscapes"
  [[ -r $root/cityscapes-time.conf && -r $root/cityscapes-sky.pl &&
     $'\n'$(<"$root/cityscapes-time.conf")$'\n' == *$'\nfailure_firework=1\n'* ]] || return 0
  /usr/bin/perl "$root/cityscapes-sky.pl" --failure </dev/null >"$TTY" 2>/dev/null &!
  return 0
}
add-zsh-hook preexec _cityscapes_preexec
add-zsh-hook precmd _cityscapes_precmd

[[ ${CITYSCAPES_SKY_TTY-} != "$TTY" ]] || return 0

() {
  emulate -L zsh
  unsetopt bgnice
  local helper="$HOME/.config/cityscapes/cityscapes-sky.pl"
  [[ -r $helper && -x /usr/bin/perl ]] || return 0
  export CITYSCAPES_SKY_TTY="$TTY"
  /usr/bin/perl "$helper" </dev/null >"$TTY" 2>/dev/null &!
}
