# tucniaK. CLI essentials
alias fd='fdfind'
alias bat='batcat'
command -v zoxide >/dev/null && eval "$(zoxide init bash)"

# fastfetch pri kazdom novom interaktivnom terminali (foot), potom
# kontrola aktualizacii s hintom. Nic sa neinstaluje automaticky,
# rozhodnutie je na pouzivatelovi. Vypnutie: TUCNIAK_NO_FASTFETCH=1,
# len kontrola aktualizacii: TUCNIAK_NO_UPDATE_CHECK=1.
case $- in
*i*)
  if [ -z "${TUCNIAK_NO_FASTFETCH:-}" ] && [ -z "${TUCNIAK_FASTFETCH_SHOWN:-}" ] \
     && command -v fastfetch >/dev/null 2>&1; then
    TUCNIAK_FASTFETCH_SHOWN=1
    fastfetch 2>/dev/null
    if [ -z "${TUCNIAK_NO_UPDATE_CHECK:-}" ]; then
      _tucniak_cache="${XDG_CACHE_HOME:-$HOME/.cache}/tucniak-update-count"
      _tucniak_now=$(date +%s)
      _tucniak_count=""
      if [ -f "$_tucniak_cache" ]; then
        read -r _tucniak_when _tucniak_count < "$_tucniak_cache" 2>/dev/null
        case "$_tucniak_when" in ''|*[!0-9]*) _tucniak_when=0 ;; esac
        if [ $((_tucniak_now - _tucniak_when)) -ge 21600 ]; then
          _tucniak_count=""
        fi
      fi
      if [ -z "$_tucniak_count" ]; then
        _tucniak_count=$(apt list --upgradable 2>/dev/null | grep -c upgradable)
        mkdir -p "$(dirname "$_tucniak_cache")" 2>/dev/null
        printf '%s %s\n' "$_tucniak_now" "$_tucniak_count" > "$_tucniak_cache" 2>/dev/null
      fi
      if [ "${_tucniak_count:-0}" -gt 0 ] 2>/dev/null; then
        printf 'Aktualizácie: %s čaká. Najnovšiu verziu dostaneš príkazom: sudo apt update && sudo apt upgrade\n' "$_tucniak_count"
      else
        printf 'Systém je aktuálny.\n'
      fi
      unset _tucniak_cache _tucniak_now _tucniak_when _tucniak_count
    fi
  fi
  ;;
esac

# Prompt oko |°> z mini tucniaK. Nacitava sa az po fastfetchi, aby
# animator nekreslil do jeho vystupu. Vypnutie animacie:
# TUCNIAK_PROMPT=still, bez oka: TUCNIAK_PROMPT=plain.
case $- in
*i*)
  [ -r "$HOME/.config/tucniak/prompt.sh" ] && . "$HOME/.config/tucniak/prompt.sh"
  ;;
esac
