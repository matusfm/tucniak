#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Kazdych 5 minut vymaze historiu schranky.
while true; do
  sleep 300
  "$HOME/.local/bin/tucniak-clipboard-wipe.sh"
done
