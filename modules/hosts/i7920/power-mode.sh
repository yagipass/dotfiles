# shellcheck shell=bash
exec 9<>"$XDG_RUNTIME_DIR/power-mode"
flock 9
if [ "${1:-}" = --force ]; then
  : >"$XDG_RUNTIME_DIR/power-mode"
fi
case "$(busctl get-property org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower OnBattery)" in
  "b true") power=battery profile=power-saver mode=1920x1080@60.004 ;;
  "b false") power=ac profile=balanced mode=1920x1080@144.000 ;;
  *) exit 1 ;;
esac
if [ "$(cat <&9)" = "$power" ]; then
  exit 0
fi
: >"$XDG_RUNTIME_DIR/power-mode"
powerprofilesctl set "$profile"
niri msg output eDP-1 mode "$mode"
echo "$power" >"$XDG_RUNTIME_DIR/power-mode"
