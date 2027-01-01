# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# |°> tucniaK. prompt: biele |, zive oko, ruzovy zobak. Ziadny dolar.
# Oko pochadza z tucniaciK., povodne prompt pinK.vinu.
# Scenare oka:
#   pokoj pri prompte   matove oko dycha, 12 urovni kazdych 100 ms,
#                       na krajoch kratka pauza, cyklus asi 2,5 sekundy
#   po chybe            cervene oko dycha v cervenych odtienoch
#   dlhy prikaz         ruzove oko pomaly pulzuje v pravom hornom rohu,
#                       od TUCNIAK_EYE_LONG_SECONDS, predvolene 5 sekund
#   prikaz caka na vstup stale matove oko v pravom hornom rohu, ked vonkajsi
#                       prikaz cita z terminalu, napriklad cat alebo sudo
#   dlhy prikaz hotovy  kratke zmurknutie oka pri prompte, len po uspechu
#   disk alebo bateria  oranzove dychajuce oko, disk od 90 percent,
#                       bateria do 20 percent a nenabija sa
#   odpojene SSH        oko zhasne, shell pri SIGHUP nakresli tmave oko
# Rohovy indikator nerusi vystup prikazu a po skonceni sa zmaze. V celo-
# obrazovkovych programoch, napriklad vim alebo less, sa nekresli.
# TUCNIAK_PROMPT=plain da |>, TUCNIAK_PROMPT=still necha oko bez animacie,
# NO_COLOR bez farieb. Prahy: TUCNIAK_EYE_DISK_WARN_PCT,
# TUCNIAK_EYE_BATTERY_WARN_PCT, TUCNIAK_EYE_LONG_SECONDS.
case $- in *i*) ;; *) return 0 2>/dev/null || exit 0 ;; esac
_tucniak_animator_pid=
_tucniak_cmd_start=0
_tucniak_prompt_hist=0
_tucniak_warn=0
_tucniak_warn_at=0
_tucniak_overlay_flag="${TMPDIR:-/tmp}/tucniak-eye-$$"
_tucniak_stop_animator() {
  if [ -n "${_tucniak_animator_pid:-}" ]; then
    kill "$_tucniak_animator_pid" 2>/dev/null
    _tucniak_animator_pid=
  fi
}
_tucniak_eye_rgb() {
  # $1 rezim mint, red, orange, pink, $2 uroven 0 az 11
  case $1 in
    red)
      case $2 in
        0) printf '255;59;48' ;; 1) printf '242;55;45' ;;
        2) printf '230;52;42' ;; 3) printf '217;48;39' ;;
        4) printf '204;44;36' ;; 5) printf '191;41;33' ;;
        6) printf '179;37;29' ;; 7) printf '166;34;26' ;;
        8) printf '153;30;23' ;; 9) printf '140;26;20' ;;
        10) printf '128;23;17' ;; *) printf '115;19;14' ;;
      esac ;;
    orange)
      case $2 in
        0) printf '255;149;0' ;; 1) printf '245;140;0' ;;
        2) printf '235;131;0' ;; 3) printf '225;122;0' ;;
        4) printf '214;113;0' ;; 5) printf '204;104;0' ;;
        6) printf '194;95;0' ;; 7) printf '184;86;0' ;;
        8) printf '173;77;0' ;; 9) printf '163;68;0' ;;
        10) printf '153;59;0' ;; *) printf '143;50;0' ;;
      esac ;;
    pink)
      case $2 in
        0) printf '255;123;172' ;; 1) printf '245;116;163' ;;
        2) printf '235;109;154' ;; 3) printf '225;102;145' ;;
        4) printf '214;95;136' ;; 5) printf '204;88;127' ;;
        6) printf '194;81;118' ;; 7) printf '184;74;109' ;;
        8) printf '173;67;100' ;; 9) printf '163;60;91' ;;
        10) printf '153;53;82' ;; *) printf '143;46;73' ;;
      esac ;;
    *)
      case $2 in
        0) printf '127;224;176' ;; 1) printf '119;213;166' ;;
        2) printf '111;202;156' ;; 3) printf '102;191;147' ;;
        4) printf '94;180;137' ;; 5) printf '86;169;127' ;;
        6) printf '78;157;117' ;; 7) printf '70;146;107' ;;
        8) printf '62;135;97' ;; 9) printf '53;124;88' ;;
        10) printf '45;113;78' ;; *) printf '37;102;68' ;;
      esac ;;
  esac
}
_tucniak_eye_line() {
  # $1 farba oka, prepise len prompt na zaciatku riadku
  printf '\0337\r\033[38;5;255m|\033[38;2;%sm°\033[0;38;5;211m>\033[0m \0338' \
    "$1" > /dev/tty 2>/dev/null
}
_tucniak_eye_corner() {
  # $1 farba oka, prazdne zmaze pravy horny roh
  _pv_rgb=$1
  _pv_size=$(stty size < /dev/tty 2>/dev/null) || return 0
  set -- $_pv_size
  _pv_cols=${2:-80}
  [ "$_pv_cols" -ge 10 ] 2>/dev/null || return 0
  if [ -n "$_pv_rgb" ]; then
    printf '\0337\033[1;%dH\033[38;5;255m|\033[38;2;%sm°\033[0;38;5;211m>\033[0m\0338' \
      $((_pv_cols - 3)) "$_pv_rgb" > /dev/tty 2>/dev/null
  else
    printf '\0337\033[1;%dH    \0338' \
      $((_pv_cols - 3)) > /dev/tty 2>/dev/null
  fi
}
_tucniak_check_warn() {
  _pv_now=${EPOCHSECONDS:-$SECONDS}
  if [ "$_tucniak_warn_at" -ne 0 ] && [ $((_pv_now - _tucniak_warn_at)) -lt 30 ]; then
    return 0
  fi
  _tucniak_warn_at=$_pv_now
  _tucniak_warn=0
  _pv_limit=${TUCNIAK_EYE_DISK_WARN_PCT:-90}
  # df s timeoutom, zaseknuty sietovy disk nesmie zaseknut prompt
  for _pv_pct in $(timeout 1 df -P / /home 2>/dev/null | awk 'NR>1 {gsub(/%/,"",$5); print $5}'); do
    if [ "$_pv_pct" -ge "$_pv_limit" ] 2>/dev/null; then
      _tucniak_warn=1
    fi
  done
  for _pv_bat in /sys/class/power_supply/BAT*; do
    [ -r "$_pv_bat/capacity" ] || continue
    read -r _pv_cap < "$_pv_bat/capacity" 2>/dev/null || continue
    read -r _pv_bstat < "$_pv_bat/status" 2>/dev/null || _pv_bstat=
    if [ "$_pv_cap" -le "${TUCNIAK_EYE_BATTERY_WARN_PCT:-20}" ] 2>/dev/null \
       && [ "$_pv_bstat" != Charging ] && [ "$_pv_bstat" != Full ]; then
      _tucniak_warn=1
    fi
  done
}
_tucniak_debug() {
  # Zaciatok pouzivatelovho prikazu. HISTCMD odlisi prikaz od PROMPT_COMMAND,
  # inak by dlhe premyslanie pri prompte vyzeralo ako dlhy prikaz.
  [ "$_tucniak_cmd_start" -ne 0 ] && return 0
  [ -n "${COMP_LINE:-}" ] && return 0
  if [ "${HISTCMD:-0}" -ne 0 ] && [ "${HISTCMD:-0}" -ne "$_tucniak_prompt_hist" ]; then
    return 0
  fi
  case $BASH_COMMAND in
    _tucniak*|__zoxide*|*PROMPT_COMMAND*) return 0 ;;
  esac
  _tucniak_cmd_start=${EPOCHSECONDS:-$SECONDS}
}
_tucniak_eye_off() {
  _tucniak_stop_animator
  rm -f "$_tucniak_overlay_flag"
  if [ "${TUCNIAK_PROMPT:-}" != "plain" ] && [ -z "${NO_COLOR:-}" ]; then
    _tucniak_eye_line '40;40;40'
    _tucniak_eye_corner '40;40;40'
  fi
}
_tucniak_hup() {
  # Odpojene SSH: tmave oko ako posledny obraz, potom normalny koniec.
  _tucniak_eye_off
  trap - HUP
  kill -HUP "$$"
}
_tucniak_animator() {
  # $1 rezim oka pri prompte, $2 zmurknutie po dlhom prikaze
  trap 'exit 0' TERM HUP
  _pv_mode=$1
  _pv_step=1
  _pv_cmd_since=0
  _pv_overlay=0
  _pv_pink_step=0
  if [ "$2" = 1 ]; then
    _tucniak_eye_line '25;45;35'
    sleep 0.18
    _tucniak_eye_line "$(_tucniak_eye_rgb "$_pv_mode" 0)"
  fi
  while kill -0 "$$" 2>/dev/null; do
    sleep 0.1
    [ -r "/proc/$$/stat" ] || break
    read -r _pv_stat < "/proc/$$/stat" || break
    # shellcheck disable=SC2086
    set -- $_pv_stat
    _pv_tpgid=${8:-}
    if [ "$_pv_tpgid" = "$$" ]; then
      # Pokoj pri prompte, oko dycha na zaciatku riadku.
      if [ "$_pv_overlay" = 1 ]; then
        _tucniak_eye_corner ''
        rm -f "$_tucniak_overlay_flag"
        _pv_overlay=0
      fi
      _pv_cmd_since=0
      _pv_pos=$((_pv_step % 22))
      if [ "$_pv_pos" -le 11 ]; then _pv_level=$_pv_pos
      else _pv_level=$((22 - _pv_pos)); fi
      _tucniak_eye_line "$(_tucniak_eye_rgb "$_pv_mode" "$_pv_level")" || exit 0
      _pv_step=$((_pv_step + 1))
      case $_pv_level in 0|11) sleep 0.15 ;; esac
    else
      # Bezi prikaz. Animator len obcas pozrie, ci je dlhy alebo caka
      # na vstup, a kresli do rohu, nie do vystupu prikazu.
      _pv_now=${EPOCHSECONDS:-$SECONDS}
      [ "$_pv_cmd_since" -eq 0 ] && _pv_cmd_since=$_pv_now
      _pv_dur=$((_pv_now - _pv_cmd_since))
      sleep 0.4
      case $_pv_tpgid in ''|*[!0-9]*) continue ;; esac
      [ -r "/proc/$_pv_tpgid/comm" ] || continue
      { read -r _pv_comm < "/proc/$_pv_tpgid/comm"; } 2>/dev/null || continue
      case $_pv_comm in
        vim|nvim|vi|nano|emacs|micro|helix|hx|yazi|less|more|most|htop|top|btop|tmux|screen|\
        fzf|man|info|lynx|w3m|cha|chawan|ranger|lf|nnn|vifm|mc|mutt|\
        neomutt|aerc|weechat|irssi) continue ;;
      esac
      _pv_wait=0
      if [ "$_pv_dur" -ge 1 ] && [ -r "/proc/$_pv_tpgid/syscall" ] \
         && { read -r _pv_sys < "/proc/$_pv_tpgid/syscall"; } 2>/dev/null; then
        # shellcheck disable=SC2086
        set -- $_pv_sys
        # read je syscall 0 na x86_64 a 63 na aarch64 a riscv64
        if [ "${1:-}" = 0 ] || [ "${1:-}" = 63 ]; then
          _pv_fd=${2#0x}
          case $_pv_fd in
            [0-9])
              _pv_link=$(readlink "/proc/$_pv_tpgid/fd/$_pv_fd" 2>/dev/null)
              case $_pv_link in
                /dev/pts/*|/dev/tty*) _pv_wait=1 ;;
              esac ;;
          esac
        fi
      fi
      if [ "$_pv_wait" = 0 ] && [ "$_pv_dur" -ge 1 ] \
         && [ -r "/proc/$_pv_tpgid/wchan" ] \
         && { read -r _pv_wchan < "/proc/$_pv_tpgid/wchan"; } 2>/dev/null; then
        # Zalozny signal, ked syscall nie je citatelny: proces spi
        # v citani terminalu a jeho stdin je terminal
        case $_pv_wchan in
          *tty_read*) _pv_wait=1 ;;
          wait_woken)
            _pv_link=$(readlink "/proc/$_pv_tpgid/fd/0" 2>/dev/null)
            case $_pv_link in
              /dev/pts/*|/dev/tty*) _pv_wait=1 ;;
            esac ;;
        esac
      fi
      if [ "$_pv_wait" = 1 ]; then
        [ "$_pv_overlay" = 0 ] && : > "$_tucniak_overlay_flag"
        _pv_overlay=1
        _tucniak_eye_corner "$(_tucniak_eye_rgb mint 0)"
      elif [ "$_pv_dur" -ge "${TUCNIAK_EYE_LONG_SECONDS:-5}" ]; then
        case $((_pv_pink_step % 8)) in
          0) _pv_level=0 ;; 1) _pv_level=3 ;; 2) _pv_level=6 ;;
          3) _pv_level=9 ;; 4) _pv_level=11 ;; 5) _pv_level=9 ;;
          6) _pv_level=6 ;; *) _pv_level=3 ;;
        esac
        _pv_pink_step=$((_pv_pink_step + 1))
        [ "$_pv_overlay" = 0 ] && : > "$_tucniak_overlay_flag"
        _pv_overlay=1
        _tucniak_eye_corner "$(_tucniak_eye_rgb pink "$_pv_level")"
      fi
    fi
  done
}
_tucniak_prompt() {
  _pv_status=$?
  _tucniak_stop_animator
  if [ -e "$_tucniak_overlay_flag" ]; then
    _tucniak_eye_corner ''
    rm -f "$_tucniak_overlay_flag"
  fi
  _pv_dur=0
  if [ "$_tucniak_cmd_start" -ne 0 ]; then
    _pv_dur=$((${EPOCHSECONDS:-$SECONDS} - _tucniak_cmd_start))
    _tucniak_cmd_start=0
  fi
  _tucniak_prompt_hist=${HISTCMD:-0}
  if [ "${TUCNIAK_PROMPT:-}" = "plain" ]; then
    PS1='|> '
  elif [ -n "${NO_COLOR:-}" ]; then
    PS1='|°> '
  else
    _tucniak_check_warn
    if [ "$_pv_status" -ne 0 ]; then
      _pv_mode=red
    elif [ "$_tucniak_warn" = 1 ]; then
      _pv_mode=orange
    else
      _pv_mode=mint
    fi
    _pv_rgb=$(_tucniak_eye_rgb "$_pv_mode" 0)
    PS1="\[\033[38;5;255m\]|\[\033[38;2;${_pv_rgb}m\]°\[\033[0;38;5;211m\]>\[\033[0m\] "
    _pv_blink=0
    if [ "$_pv_dur" -ge "${TUCNIAK_EYE_LONG_SECONDS:-5}" ] && [ "$_pv_status" -eq 0 ]; then
      _pv_blink=1
    fi
    if [ "${TUCNIAK_PROMPT:-}" != "still" ] && [ -t 1 ] && [ -w /dev/tty ]; then
      _tucniak_animator "$_pv_mode" "$_pv_blink" &
      _tucniak_animator_pid=$!
      disown "$_tucniak_animator_pid" 2>/dev/null || true
    fi
  fi
  export PS1
  return "$_pv_status"
}
if [ -n "${BASH_VERSION:-}" ]; then
  case ";${PROMPT_COMMAND:-};" in
    *";_tucniak_prompt;"*) ;;
    *) PROMPT_COMMAND="_tucniak_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
  esac
  export PROMPT_COMMAND
  # Cudzie trap-y neprepisujeme, bez DEBUG trap-u len nezmurkne po dlhom
  # prikaze a bez EXIT trap-u oko pri odpojeni nezhasne. EXIT trap bezi
  # aj pri SIGHUP v idle, samotny HUP trap v interaktivnom bashi nie.
  [ -z "$(trap -p DEBUG)" ] && trap _tucniak_debug DEBUG
  [ -z "$(trap -p HUP)" ] && trap _tucniak_hup HUP
  [ -z "$(trap -p EXIT)" ] && trap _tucniak_eye_off EXIT
  _tucniak_prompt
fi
