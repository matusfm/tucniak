#!/bin/sh
# Kazdych 5 minut vymaze historiu schranky.
while true; do
  sleep 300
  "$HOME/.local/bin/tucniak-clipboard-wipe.sh"
done
