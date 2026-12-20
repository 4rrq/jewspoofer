#!/usr/bin/env bash
# jewspoofer 
# usage: sudo ./jewspoofer <wine-prefix> [interface] [--dry-run]
set -euo pipefail

pfx="${1:-}"
iface="${2:-eno1}"
dry=0
for arg in "$@"; do [[ $arg == "--dry-run" ]] && dry=1; done
[[ -n $pfx ]] || { echo "usage: sudo $0 <wine-prefix> [interface] [--dry-run]" >&2; exit 1; }
[[ -d $pfx ]] || { echo "[!] prefix not found at $pfx" >&2; exit 1; }
[[ $dry -eq 1 ]] || [[ $(id -u) -eq 0 ]] || { echo "[!] run as root (sudo)" >&2; exit 1; }

cat <<'ART'

⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣼⣧⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣼⡿⢿⣷⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⣀⣀⣀⣀⣀⣀⢀⣾⡿⣁⣈⣿⣷⣀⣀⣀⣀⣀⣀⣀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠙⣿⣿⠿⠿⢏⣾⡟⠽⠿⠿⠿⢿⣿⡿⠿⠿⣿⣿⠏⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠘⣿⣧⢠⣾⡟⠀⠀⠀⠀⠀⠀⢻⣿⡄⣴⣿⠋⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠘⣿⣯⠛⠀⠀⠀⠀⠀⠀⠀⠀⢻⣿⡜⠃⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⢠⣏⣿⣧⡀⠀⠀⠀⠀⠀⠀⠀⣴⡽⣿⣄⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⣰⣿⠏⠈⢿⣷⡀⠀⠀⠀⠀⢀⣼⡿⠁⠹⣿⣆⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⣰⣿⣿⣾⣿⣿⣿⣿⣿⣿⣿⣟⣾⡿⣽⣿⣷⣿⣿⣦⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⢳⣶⡄⢀⣾⡿⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢻⣿⣾⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠻⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀

ART
echo "[i] jewspoofer · prefix=$pfx · iface=$iface"

dmi_dir=/run/jewspoofer
mkdir -p "$dmi_dir"
mounts=()
cleanup() {
# clean stuff up
  [[ ${CLEANUP_MOUNTS:-1} -eq 1 ]] || return 0
  for m in "${mounts[@]}"; do umount "$m" 2>/dev/null || true; done
}
trap cleanup EXIT

read -r new_guid < /proc/sys/kernel/random/uuid
new_name="DESKTOP-$(tr -dc 'A-Z0-9' < /dev/urandom | head -c 7)"
new_board=$(openssl rand -hex 8)
read -r new_uuid < /proc/sys/kernel/random/uuid
new_volserial=$(openssl rand -hex 4)

echo "[i] MachineGuid : $new_guid"
echo "[i] ComputerName: $new_name"
echo "[i] Board serial: $new_board"
echo "[i] Product UUID: $new_uuid"
echo "[i] Vol serial  : $new_volserial"
if [[ $dry -eq 1 ]]; then echo "[i] dry-run, exiting"; exit 0; fi

add_reg() {
  if command -v wine >/dev/null 2>&1; then
    WINEPREFIX="$pfx" wine reg add "$1" /v "$2" /d "$3" /f >/dev/null 2>&1 || true
  else
    sed -i "s|\"$2\"=\"[^\"]*\"|\"$2\"=\"$3\"|g" "$pfx/system.reg" 2>/dev/null || true
  fi
}
add_reg 'HKLM\Software\Microsoft\Cryptography' MachineGuid "$new_guid"
add_reg 'HKLM\System\CurrentControlSet\Control\ComputerName\ComputerName' ComputerName "$new_name"
add_reg 'HKLM\System\CurrentControlSet\Control\ComputerName\ActiveComputerName' ComputerName "$new_name"
echo "[+] spoofed registry"

printf 'Local Disk\n'           > "$pfx/drive_c/.windows-label.tmp"
printf '%s\n' "$new_volserial"  > "$pfx/drive_c/.windows-serial.tmp"
mv -f "$pfx/drive_c/.windows-label.tmp"  "$pfx/drive_c/.windows-label"
mv -f "$pfx/drive_c/.windows-serial.tmp" "$pfx/drive_c/.windows-serial"
echo "[+] spoofed volume label"

find "$pfx/drive_c/users" -maxdepth 5 -type d \
  \( -name Crashes -o -name Logs \) -path '*/Saved/*' -exec rm -rf {} + 2>/dev/null || true
echo "[+] cleaned UE4/UE5 cache"

while IFS= read -r f; do
  { read -r sentry_uuid < /proc/sys/kernel/random/uuid; openssl rand -hex 16; } > "$f"
  rm -f "$(dirname "$f")"/*.run.lock
  echo "[+] spoofed sentry: $(basename "$(dirname "$(dirname "$f")")")"
done < <(find "$pfx/drive_c/users" -maxdepth 6 -name installation_id -path '*/.sentry-native/*' 2>/dev/null)

if command -v macchanger >/dev/null 2>&1; then
  ip link set dev "$iface" down
  macchanger -r "$iface" >/dev/null
  ip link set dev "$iface" up
  echo "[+] mac via macchanger: $iface"
else
  # make a random local mac and set it with ip
  new_mac=$(python3 - <<'PY'
import secrets
b = bytearray(secrets.token_bytes(6)); b[0] = (b[0] & 0xfe) | 0x02
print(":".join(f"{x:02x}" for x in b))
PY
)
  ip link set dev "$iface" down
  ip link set dev "$iface" address "$new_mac"
  ip link set dev "$iface" up
  echo "[+] mac via ip: $iface ($new_mac)"
fi
sleep 2

bind_dmi() {
  # sysfs is read only so we mount a fake file over it. i hate this
  printf '%s\n' "$2" > "$dmi_dir/$1"
  if mount --bind "$dmi_dir/$1" "/sys/class/dmi/id/$1" 2>/dev/null; then
    mounts+=("/sys/class/dmi/id/$1")
    echo "[+] spoofed $1"
  else
    echo "[!] failed to spoof $1" >&2
  fi
}
bind_dmi board_serial   "$new_board"
bind_dmi product_uuid   "$new_uuid"
bind_dmi product_serial "$new_name"

echo
echo "[!] turn on your VPN before launching. the ban is ip based lol" >&2
