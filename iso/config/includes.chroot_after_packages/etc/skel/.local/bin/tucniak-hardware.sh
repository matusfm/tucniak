#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. hardver: detekcia NVIDIA, kodekov, fingerprintu a ThinkPad ventilatora
# (thinkfan) s ponukou instalacie.
# Nic sa neinstaluje automaticky, kazdy krok potvrdzuje pouzivatel.
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
say() { if [ "$L" = en ]; then echo "$2"; else echo "$1"; fi; }
ask() { # $1 sk otazka, $2 en otazka; vrati 0 pri ano
  if [ "$L" = en ]; then printf '%s [y/N] ' "$2"; else printf '%s [a/N] ' "$1"; fi
  read -r a
  case "$a" in a|A|y|Y|ano|yes) return 0 ;; *) return 1 ;; esac
}
sim() { # simulacia instalacie pred otazkou, nic neinstaluje
  say "  Simulácia inštalácie (apt-get -s install $*):" \
      "  Install simulation (apt-get -s install $*):"
  apt-get -s install "$@" 2>&1 | tail -n 40
  echo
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
    sim nvidia-driver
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
  # shellcheck disable=SC2086
  sim $missing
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
  sim fprintd libpam-fprintd usbutils
  if ask "Nainštalovať fprintd a skúsiť zapísať odtlačok?" \
         "Install fprintd and try enrolling a finger?"; then
    sudo apt update && sudo apt install -y fprintd libpam-fprintd usbutils
    fprintd-enroll || say "Zapísanie zlyhalo, čítačka asi nie je podporovaná." \
                          "Enroll failed, the reader is probably unsupported."
  fi
fi
echo

# --- Lenovo ThinkPad: thinkfan ---
say "Ventilátor (Lenovo ThinkPad):" "Fan (Lenovo ThinkPad):"
vendor=$(cat /sys/devices/virtual/dmi/id/sys_vendor 2>/dev/null || echo "")
family=$(cat /sys/devices/virtual/dmi/id/product_family 2>/dev/null || echo "")
product=$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null || echo "")
is_thinkpad=0
case "$vendor $family $product" in
  *[Tt]hink[Pp]ad*) is_thinkpad=1 ;;
esac
# /proc/acpi/ibm/fan existuje len s thinkpad_acpi, to je najistejsi znak
[ -e /proc/acpi/ibm/fan ] && is_thinkpad=1
if [ "$is_thinkpad" -eq 1 ]; then
  say "  Našiel sa ThinkPad ($vendor $family $product)." \
      "  ThinkPad found ($vendor $family $product)."
  if [ -e /proc/acpi/ibm/fan ]; then
    grep -E '^(status|speed|level):' /proc/acpi/ibm/fan | sed 's/^/  /' || true
  fi
  if command -v thinkfan >/dev/null 2>&1 && systemctl is-active --quiet thinkfan 2>/dev/null; then
    say "  thinkfan beží, ventilátor riadi podľa teploty." \
        "  thinkfan is running, the fan follows the temperature."
  else
    say "  thinkfan stíši ventilátor, pri nízkej teplote ho vypne." \
        "  thinkfan quiets the fan and stops it at low temperature."
    say "  Inštalácia: balík thinkfan, fan_control=1 pre thinkpad_acpi" \
        "  Install: thinkfan package, fan_control=1 for thinkpad_acpi"
    say "  a config /etc/thinkfan.yaml (0 do 50 C, plný výkon od 65 C)." \
        "  and /etc/thinkfan.yaml (off up to 50 C, full speed from 65 C)."
    sim thinkfan
    if ask "Nainštalovať a zapnúť thinkfan?" "Install and enable thinkfan?"; then
      sudo apt update && sudo apt install -y thinkfan
      # zalohy povodnych configov, ak existuju
      for f in /etc/modprobe.d/thinkfan.conf /etc/thinkfan.yaml; do
        if [ -f "$f" ]; then sudo cp -a "$f" "$f.bak-tucniak"; fi
      done
      echo "options thinkpad_acpi fan_control=1" | sudo tee /etc/modprobe.d/thinkfan.conf >/dev/null
      sudo tee /etc/thinkfan.yaml >/dev/null <<'YAML'
sensors:
  - tpacpi: /proc/acpi/ibm/thermal
fans:
  - tpacpi: /proc/acpi/ibm/fan
levels:
  - [0, 0, 50]
  - [1, 48, 60]
  - [2, 55, 65]
  - [3, 60, 70]
  - [7, 65, 32767]
YAML
      # fan_control plati az po opatovnom nacitani modulu
      sudo modprobe -r thinkpad_acpi 2>/dev/null || true
      sudo modprobe thinkpad_acpi
      sudo systemctl enable --now thinkfan || sudo systemctl restart thinkfan
      if systemctl is-active --quiet thinkfan; then
        say "  thinkfan beží. Ventilátor by mal do minúty stíchnuť." \
            "  thinkfan is running. The fan should quiet down within a minute."
        if [ -e /proc/acpi/ibm/fan ]; then
          grep -E '^(status|speed|level):' /proc/acpi/ibm/fan | sed 's/^/  /' || true
        fi
      else
        say "  thinkfan sa nepodarilo spustiť, pozri: systemctl status thinkfan" \
            "  thinkfan failed to start, check: systemctl status thinkfan"
      fi
    fi
  fi
else
  say "  ThinkPad sa nenašiel, thinkfan netreba." \
      "  No ThinkPad found, thinkfan is not needed."
fi
echo
say "Hotovo." "Done."
