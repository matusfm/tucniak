#!/bin/sh
# tucniaK. hardver: detekcia NVIDIA, kodekov a fingerprintu s ponukou instalacie.
# Nic sa neinstaluje automaticky, kazdy krok potvrdzuje pouzivatel.
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
say() { if [ "$L" = en ]; then echo "$2"; else echo "$1"; fi; }
ask() { # $1 sk otazka, $2 en otazka; vrati 0 pri ano
  if [ "$L" = en ]; then printf '%s [y/N] ' "$2"; else printf '%s [a/N] ' "$1"; fi
  read -r a
  case "$a" in a|A|y|Y|ano|yes) return 0 ;; *) return 1 ;; esac
}

clear
say "tucniaK. hardvér" "tucniaK. hardware"
echo

# --- Grafika / NVIDIA ---
say "Grafika:" "Graphics:"
if command -v lspci >/dev/null 2>&1; then
  lspci | grep -iE 'vga|3d|display' || true
else
  say "  lspci chýba (balík pciutils)" "  lspci missing (pciutils package)"
fi
if command -v lspci >/dev/null 2>&1 && lspci | grep -qi nvidia; then
  if dpkg -s nvidia-driver >/dev/null 2>&1; then
    say "  NVIDIA ovládač je nainštalovaný." "  NVIDIA driver is installed."
  else
    say "  Našla sa NVIDIA karta bez ovládača nvidia-driver." \
        "  NVIDIA card found without the nvidia-driver package."
    say "  Ovládač je v non-free, po inštalácii treba reštart." \
        "  The driver is in non-free, a reboot is needed after install."
    if ask "Nainštalovať nvidia-driver?" "Install nvidia-driver?"; then
      sudo apt update && sudo apt install -y nvidia-driver
      say "Hotovo, reštartuj počítač." "Done, reboot the computer."
    fi
  fi
else
  say "  NVIDIA karta sa nenašla, ovládač netreba." \
      "  No NVIDIA card found, no driver needed."
fi
echo

# --- Kodeky ---
say "Kodeky:" "Codecs:"
missing=""
for p in ffmpeg gstreamer1.0-libav gstreamer1.0-plugins-good \
         gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly; do
  if dpkg -s "$p" >/dev/null 2>&1; then
    echo "  ok      $p"
  else
    echo "  chyba   $p"
    missing="$missing $p"
  fi
done
if [ -n "$missing" ]; then
  if ask "Doinštalovať chýbajúce kodeky?" "Install the missing codecs?"; then
    # shellcheck disable=SC2086
    sudo apt update && sudo apt install -y $missing
  fi
else
  say "  Všetky bežné kodeky sú nainštalované." "  All common codecs are installed."
fi
echo

# --- Fingerprint ---
say "Fingerprint (odtlačok prsta):" "Fingerprint:"
if command -v fprintd-list >/dev/null 2>&1; then
  if fprintd-list "$USER" 2>/dev/null | grep -qiE 'finger|odtlac'; then
    fprintd-list "$USER" 2>/dev/null || true
  else
    say "  fprintd beží, odtlačok zatiaľ nie je zapísaný." \
        "  fprintd is present, no finger enrolled yet."
    if ask "Zapísať odtlačok teraz (fprintd-enroll)?" "Enroll a finger now (fprintd-enroll)?"; then
      fprintd-enroll
    fi
  fi
else
  # bez fprintd skusime aspon zistit, ci je citacka na USB
  if command -v lsusb >/dev/null 2>&1; then lsusb; fi
  say "  fprintd nie je nainštalovaný. Ak máš čítačku odtlačkov," \
      "  fprintd is not installed. If you have a fingerprint reader,"
  say "  inštalácia pridá fprintd a libpam-fprintd, potom sa zapíše odtlačok." \
      "  installing adds fprintd and libpam-fprintd, then you enroll a finger."
  say "  Pozor: nie každá čítačka je podporovaná, najmä novšie Goodix." \
      "  Note: not every reader is supported, especially newer Goodix ones."
  if ask "Nainštalovať fprintd a skúsiť zapísať odtlačok?" \
         "Install fprintd and try enrolling a finger?"; then
    sudo apt update && sudo apt install -y fprintd libpam-fprintd usbutils
    fprintd-enroll || say "Zapísanie zlyhalo, čítačka asi nie je podporovaná." \
                          "Enroll failed, the reader is probably unsupported."
  fi
fi
echo
say "Hotovo." "Done."
