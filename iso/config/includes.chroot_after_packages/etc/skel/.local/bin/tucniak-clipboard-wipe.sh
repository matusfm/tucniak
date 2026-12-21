#!/bin/sh
# Vymaze historiu schranky (cliphist) aj aktualny obsah schranky.
cliphist wipe 2>/dev/null || true
wl-copy --clear 2>/dev/null || true
