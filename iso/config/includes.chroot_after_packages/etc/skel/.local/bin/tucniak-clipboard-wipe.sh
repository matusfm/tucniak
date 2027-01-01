#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Vymaze historiu schranky (cliphist) aj aktualny obsah schranky.
cliphist wipe 2>/dev/null || true
wl-copy --clear 2>/dev/null || true
