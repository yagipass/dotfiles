# i7920

NixOS on a Mouse Computer laptop, dual-booted with Windows from one 512 GB NVMe SSD.

The configuration finds its partitions by GPT name, so it holds no disk IDs.

| GPT name   | Mount point | Size                    | Contents                                             |
| ---------- | ----------- | ----------------------- | ---------------------------------------------------- |
| `ESP`      | `/efi`      | Unchanged               | The existing Windows ESP, shared and never formatted |
| Any (`C:`) | None        | 220 GiB                 | Windows, never mounted                               |
| `XBOOTLDR` | `/boot`     | 2 GiB                   | New, FAT32, NixOS kernels and initrds                |
| `nixos`    | `/`         | The rest, about 250 GiB | New, ext4                                            |

Follow the steps in order and stop at the first check that fails. Linux does not write to the SSD before step 4.

## 1. Prepare Windows

1. Copy your files to another disk and create a Windows recovery drive on a USB stick.
2. In an administrator PowerShell, check BitLocker. If protection is on, save the recovery key outside this PC, then suspend protection.

   ```powershell
   manage-bde -status C:
   manage-bde -protectors -get C:
   manage-bde -protectors -disable C: -RebootCount 0
   ```

3. Turn off hibernation, which also turns off Fast Startup, and read the smallest size `C:` can shrink to.

   ```powershell
   powercfg /h off
   (Get-PartitionSupportedSize -DriveLetter C).SizeMin / 1GB
   ```

4. If the result is below 220, set `C:` to 220 GiB and leave the freed space unallocated. `GB` means GiB in PowerShell.

   ```powershell
   Resize-Partition -DriveLetter C -Size 220GB
   ```

5. Restart Windows to confirm that it still boots, then shut it down.
6. In the firmware setup, turn off Secure Boot, because this configuration does not sign its boot files. Do not change the storage mode.

## 2. Check the machine

Connect the power adapter, boot the NixOS Live USB in UEFI mode, and connect another USB drive for backups. Set its mount point, then collect the facts below. These commands do not change the SSD.

```sh
disk=/dev/nvme0n1
backup=/run/media/nixos/<drive>
```

```sh
{
  cat /sys/firmware/efi/fw_platform_size
  bootctl status --no-pager
  lsblk -o NAME,MODEL,SIZE,FSTYPE,PARTTYPENAME,PARTLABEL
  sudo sgdisk -p "$disk"
  lspci -D -nnk
  sudo nixos-generate-config --no-filesystems --show-hardware-config
  lsusb
  rfkill list
  cat /proc/asound/cards /proc/bus/input/devices /sys/power/mem_sleep
  ls -l /sys/class/drm
  sudo dmesg --level=err,warn
} 2>&1 | tee "$backup/i7920.txt"
```

The file can contain hardware addresses, so do not commit it.

These must match before you install:

| Information              | Expected                                                                          |
| ------------------------ | --------------------------------------------------------------------------------- |
| `fw_platform_size`       | `64`. An error means that the USB drive was booted in legacy mode                 |
| Secure Boot              | Disabled                                                                          |
| Disk                     | `/dev/nvme0n1` is the SN520, with one EFI System partition and about 250 GiB free |
| GPUs                     | Intel at `0000:00:02.0` and NVIDIA at `0000:01:00.0`                              |
| Network                  | The Wi-Fi and Ethernet devices each show `Kernel driver in use`                   |
| Generated kernel modules | `availableKernelModules` and `kernelModules` match `boot` in `default.nix`        |

These are still unknown and decide later changes to `default.nix`:

| Information                            | Decides                                              |
| -------------------------------------- | ---------------------------------------------------- |
| Bluetooth adapter in `lsusb`           | Whether it needs extra firmware                      |
| Sound cards                            | Whether the speakers and microphone need extra setup |
| Input devices                          | Fn keys                                              |
| GPU of each output in `/sys/class/drm` | How to drive external displays                       |
| `mem_sleep`                            | Suspend mode                                         |
| Firmware errors in the kernel log      | Missing firmware                                     |

## 3. Back up the boot partition

Set `esp` to the number of the EFI System partition. The installer replaces the fallback loader on this partition, so keep the copy until both systems boot.

```sh
esp=<number>
```

```sh
sudo mkdir -p /tmp/esp
sudo mount -o ro "${disk}p$esp" /tmp/esp
ls /tmp/esp/EFI/Microsoft/Boot/bootmgfw.efi
df -h /tmp/esp
sudo umount /tmp/esp
sudo sgdisk --backup="$backup/gpt.bin" "$disk"
sudo dd if="${disk}p$esp" of="$backup/esp.img" bs=1M
sudo efibootmgr | tee "$backup/efibootmgr.txt"
sync
ls -l "$backup"
```

`bootmgfw.efi` must exist, at least 10 MiB must be free, and the four backup files must not be empty.

## 4. Partition and format

Preview the new table first. `--pretend` writes nothing.

```sh
plan="-c $esp:ESP -n 0:0:+2G -t 0:ea00 -c 0:XBOOTLDR -n 0:0:0 -t 0:8300 -c 0:nixos"
sudo sgdisk --pretend $plan -p "$disk"
```

Compare it with `sgdisk -p` in `i7920.txt`. Continue only if every existing partition keeps its start and end, `XBOOTLDR` is 2.0 GiB, and `nixos` is about 250 GiB.

```sh
sudo sgdisk $plan "$disk"
sudo partprobe "$disk"
sudo udevadm settle
lsblk -o NAME,SIZE,FSTYPE,PARTLABEL "$disk"
```

Continue only if `XBOOTLDR` and `nixos` show no `FSTYPE`. The next commands erase both.

```sh
sudo mkfs.fat -F 32 /dev/disk/by-partlabel/XBOOTLDR
sudo mkfs.ext4 /dev/disk/by-partlabel/nixos
sudo mount /dev/disk/by-partlabel/nixos /mnt
sudo mkdir /mnt/boot /mnt/efi
sudo mount -o umask=0077 /dev/disk/by-partlabel/XBOOTLDR /mnt/boot
sudo mount -o umask=0077 /dev/disk/by-partlabel/ESP /mnt/efi
findmnt -R /mnt
```

## 5. Install

1. Clone the repository onto the new system.

   ```sh
   export NIX_CONFIG='experimental-features = nix-command flakes'
   repo=/mnt/home/yagipass/ghq/github.com/yagipass/dotfiles
   sudo --preserve-env=NIX_CONFIG nix run nixpkgs#git -- clone https://github.com/yagipass/dotfiles.git "$repo"
   ```

2. Install, then set the user password.

   ```sh
   sudo --preserve-env=NIX_CONFIG nixos-install --flake "$repo#i7920"
   sudo nixos-enter --root /mnt -c 'chown -R yagipass:users /home/yagipass && passwd yagipass'
   ```

## 6. After the first boot

1. Start Windows from the systemd-boot menu. If you suspended BitLocker, turn it back on from there.

   ```powershell
   manage-bde -protectors -enable C:
   ```

2. Start NixOS and check the boot entries, GPU, sound, and Bluetooth.

   ```sh
   sudo bootctl list
   nvidia-smi
   nix shell nixpkgs#mesa-demos -c nvidia-offload glxinfo -B
   wpctl status
   bluetoothctl show
   ```

3. In 1Password, turn on "Settings → General → Start at login". The SSH agent runs only while 1Password runs.
4. In 1Password, enable "Settings → Developer → Integrate with 1Password CLI" and "Use the SSH agent", then run `just secrets` in the checkout.

The hardware clock is kept in local time, as Windows expects. The keyboard backlight is turned off at boot and after resume.

## Use the desktop

The desktop is Niri with the Noctalia shell. Log in at the text greeter, then use these keys. `Mod` is the Windows key. The keys follow OmniWM on the Mac, with Option as `Mod`.

| Key                             | Action                                 |
| ------------------------------- | -------------------------------------- |
| `Mod+Shift+/`                   | Show the key list                      |
| `Mod+Space`                     | Open the launcher                      |
| `Mod+Shift+Return`              | Open Ghostty                           |
| `Mod+Alt+S`                     | Open the control center                |
| `Mod+Shift+,`                   | Open the Noctalia settings             |
| `Mod+Alt+L`                     | Lock the screen                        |
| `Mod+Shift+E`                   | Open the session menu                  |
| `Mod+Q`                         | Close the window                       |
| `Mod+arrow`                     | Focus another window                   |
| `Mod+Shift+arrow`               | Move the window                        |
| `Mod+Ctrl+Shift+Left/Right`     | Move the column                        |
| `Mod+1` to `Mod+9`              | Go to a workspace                      |
| `Mod+Shift+1` to `Mod+Shift+9`  | Move the window to a workspace         |
| `Mod+Ctrl+Tab`                  | Go to the previous workspace           |
| `Mod+Tab`                       | Go to the previous window              |
| `Mod+Alt+arrow`, `Ctrl+Alt+Tab` | Focus another monitor                  |
| `Mod+Alt+Shift+arrow`           | Move the column to another monitor     |
| `Mod+.`, `Mod+,`                | Cycle the column width                 |
| `Mod+-`, `Mod+^`                | Narrow or widen the column             |
| `Mod+Ctrl+T`                    | Show the column as tabs                |
| `Mod+Shift+F`                   | Maximize the column                    |
| `Mod+Return`                    | Show the window in full screen         |
| `Mod+Shift+O`                   | Open the overview                      |
| `Print`                         | Take a screenshot                      |
| `Mod+Alt+Escape`                | Stop the app keys until the next login |
| `Ctrl+Alt+Delete`               | Leave Niri, even if Noctalia has ended |

In every app except Ghostty, xremap turns these keys into the `Ctrl` keys that Linux apps use, so they work like Command on the Mac.

| Key                          | Sends                          | Action                              |
| ---------------------------- | ------------------------------ | ----------------------------------- |
| `Mod+C`                      | `Ctrl+C`                       | Copy                                |
| `Mod+V`                      | `Ctrl+V`                       | Paste                               |
| `Mod+X`                      | `Ctrl+X`                       | Cut                                 |
| `Mod+A`                      | `Ctrl+A`                       | Select all                          |
| `Mod+Z`                      | `Ctrl+Z`                       | Undo                                |
| `Mod+Shift+Z`                | `Ctrl+Shift+Z`                 | Redo                                |
| `Mod+S`                      | `Ctrl+S`                       | Save                                |
| `Mod+F`                      | `Ctrl+F`                       | Find                                |
| `Mod+T`                      | `Ctrl+T`                       | New tab                             |
| `Mod+Shift+T`                | `Ctrl+Shift+T`                 | Reopen the closed tab               |
| `Mod+W`                      | `Ctrl+W`                       | Close the tab                       |
| `Mod+Shift+[`, `Mod+Shift+]` | `Ctrl+PageUp`, `Ctrl+PageDown` | Previous and next tab               |
| `Mod+N`                      | `Ctrl+N`                       | New window                          |
| `Mod+L`                      | `Ctrl+L`                       | Go to the address bar               |
| `Mod+R`                      | `Ctrl+R`                       | Reload                              |
| `Mod+P`                      | `Ctrl+P`                       | Open a file in Zed, print in Chrome |
| `Mod+Shift+P`                | `Ctrl+Shift+P`                 | Open the Zed command palette        |

- Ghostty copies and pastes with `Mod+C` and `Mod+V` itself, and keeps `Ctrl+C`, `Ctrl+D`, and `Ctrl+Z` for the terminal. Other terminals, such as the terminal panel in Zed, get `Ctrl+C` from `Mod+C`, which stops the running command.
- Where an app key and an OmniWM window key are the same, the window key wins. These are `Mod+1` to `Mod+9`, the arrows, `Mod+-`, `Mod+^`, `Mod+,`, `Mod+.`, `Mod+Return`, and `Mod+Shift+F`. In apps, use `Ctrl` for them, such as `Ctrl+1` for the first tab. `Mod+T` is the one exception. It opens a tab, and `Mod+Ctrl+T` shows the column as tabs.
- CapsLock is another `Ctrl`, also at the greeter and on the text console. Both `Ctrl` keys stay. While xremap runs, it turns CapsLock into the left `Ctrl` before it matches keys, so `Mod+CapsLock+C` works like `Mod+Ctrl+C`. XKB changes CapsLock only when xremap does not run, so no key press is changed twice.
- xremap asks Niri which window has the focus. When no window has it, as in the launcher and on the lock screen, or when Niri does not answer, `Mod` keys pass unchanged. Use `Ctrl` there.
- xremap starts with Niri and stops when Niri ends, also at a logout. A udev rule lets only the user of the active local session open keyboards and `/dev/uinput`, so your user is in neither the `input` nor the `uinput` group. On a text console, xremap still reads the keyboard it opened and passes the keys on, so log out of Niri before someone else logs in there.
- `Mod+Alt+Escape` stops the app keys, and `systemctl --user start xremap` starts them again. If the keyboard stops responding, log out from the session menu with the touchpad, which stops xremap. To remove the app keys for good, delete `modules/xremap`.
- Workspaces 1 to 9 always exist, as in OmniWM. Niri adds an empty workspace below them.
- The screen locks after 10 minutes without input and turns off after 11 minutes.
- The laptop locks and suspends when you close the lid, press the power button, or choose "Suspend" in the session menu. With an external display connected, it stays on when you close the lid.
- Niri renders on the Intel GPU. Run `nvidia-offload <command>` to use the NVIDIA GPU for one program.
- Noctalia saves the changes from its settings window in `~/.local/state/noctalia/settings.toml`. They override this repository until you delete that file.

## Register your face

Howdy reads the infrared camera at `/dev/v4l/by-path/pci-0000:00:14.0-usb-0:13:1.2-video-index0`. This path names the USB port and interface, so it stays the same when the `/dev/video*` numbers change. The greeter and the lock screen try your face first and fall back to the password. `sudo` and polkit ask only for the password.

Howdy does not guarantee the spoofing resistance of Windows Hello. Its authors warn that a person who looks like you, or a well-printed photo of you, may be enough to pass. Treat face login as a convenience, and keep a strong password.

1. Register your face. To add another model, run the command again in different light.

   ```sh
   sudo howdy add
   ```

2. Check the recognition. The command opens a window with the camera image. The window labels a recognized face with its model and a certainty. A lower certainty is a closer match, and Howdy accepts values below 3.5. To close the window, press any key in it or `Ctrl+C` in the terminal.

   ```sh
   sudo howdy test
   ```

At the greeter, enter your user name and look at the camera. At the lock screen, press Enter with the field empty. A login by face leaves the GNOME keyring locked, because the keyring unlocks only with the login password.

Howdy keeps the face models in `/var/lib/howdy/models`, outside this repository. Only root can change them. Only root and members of the `howdy` group can read them, and your user is the only member. `sudo howdy list` shows them, and `sudo howdy clear` deletes them.

## Save power

Noctalia hooks run the `power-mode` script at login and when the battery state changes. The script sets the power profile through power-profiles-daemon and the `eDP-1` mode through Niri.

| Power source | Power profile | `eDP-1` mode        |
| ------------ | ------------- | ------------------- |
| AC           | `balanced`    | `1920x1080@144.000` |
| Battery      | `power-saver` | `1920x1080@60.004`  |

The script reads UPower `OnBattery` and applies the matching row at login. After that, it applies a row only when the power source changes. A profile that you choose in the control center stays until you plug in or unplug the charger, or until Noctalia restarts. The profile and the mode stay the same across suspend. If you plug in or unplug the charger during suspend, the script applies the new row after resume. The script empties the record at login and before it changes a setting. It writes the record only after it sets both the profile and the mode. If a run fails partway, the record stays empty, so the next hook applies the row again.

The on-machine survey measured these power draws:

| Setting                  | Power draw |
| ------------------------ | ---------- |
| `balanced` and 144 Hz    | 16.80 W    |
| `power-saver` and 144 Hz | 15.24 W    |
| `power-saver` and 60 Hz  | 12.89 W    |

The survey also found 14.6% battery health, a CPU temperature of 44 °C, and an SSD temperature of 44.9 °C.

These settings stay unchanged:

- `hardware.nvidia.powerManagement.finegrained` stays off. The GTX 1060 is a Pascal GPU, so this configuration does not force NVIDIA runtime D3 on it.
- Fan control is unchanged.
- Periodic TRIM already runs through the NixOS `fstrim.timer`.

To measure again, unplug the charger and run this command. `energy-rate` is the power draw, and `capacity` is the battery health.

```sh
upower -i "$(upower -e | grep BAT)"
```

## Check the desktop

Check these on the machine after you move to Niri.

| Do this                                                                                                                 | Expect this                                                       |
| ----------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| Type `@`, `:`, and `^` at the greeter                                                                                   | The symbols match the JIS keycaps                                 |
| Run `journalctl --user -u niri -b \| grep 'render node'` and `ls -l /dev/dri/by-path/pci-0000:00:02.0-render`           | Both name the same `renderD` device                               |
| Run `nix shell nixpkgs#mesa-demos -c nvidia-offload glxinfo -B`                                                         | The renderer is NVIDIA                                            |
| Unplug the charger                                                                                                      | The bar shows the battery level and that it discharges            |
| Unplug the charger, then run `powerprofilesctl get` and `niri msg outputs`                                              | `power-saver`, and `eDP-1` shows `1920x1080 @ 60.004 Hz`          |
| Plug in the charger, then run the same two commands                                                                     | `balanced`, and `eDP-1` shows `1920x1080 @ 144.000 Hz`            |
| On battery, log out and log in. Then run the same two commands                                                          | `power-saver`, and `eDP-1` shows `1920x1080 @ 60.004 Hz`          |
| On AC, suspend, unplug the charger, resume, and unlock. Then run the same two commands                                  | `power-saver`, and `eDP-1` shows `1920x1080 @ 60.004 Hz`          |
| On AC, choose `performance` in the control center. Wait until the battery is fully charged                              | `powerprofilesctl get` still prints `performance`                 |
| Run `systemctl status fstrim.timer`                                                                                     | The timer is active                                               |
| Connect to Wi-Fi and to a Bluetooth device from the control center                                                      | Both connect, and Wi-Fi reconnects after a restart                |
| Press the volume, mute, and brightness keys                                                                             | The level changes and shows on the screen                         |
| Run `noctalia msg notification-show test`                                                                               | A notification shows                                              |
| Press `Mod+Alt+L`, then type the password                                                                               | The screen locks and unlocks                                      |
| Before you register a face, log in at the greeter and unlock the lock screen with the password                          | Both accept the password                                          |
| Log in at the greeter while you face the camera                                                                         | The session starts without the password                           |
| Press `Mod+Alt+L`, then press Enter with the field empty while you face the camera                                      | The screen unlocks                                                |
| Look away from the camera, press `Mod+Alt+L`, then type the password                                                    | The screen unlocks after the face scan gives up                   |
| Run `sudo modprobe -r uvcvideo`, press `Mod+Alt+L`, and type the password. Then run `sudo modprobe uvcvideo`            | The screen unlocks with the password                              |
| Run `sudo -k true`                                                                                                      | It asks for the password, and the infrared light stays off        |
| Leave the laptop idle for 11 minutes                                                                                    | The screen locks, then turns off                                  |
| Close the lid, open it, and unlock. Do this twice, a minute apart                                                       | The screen is locked each time, and the keyboard backlight is off |
| Press Zenkaku/Hankaku in Ghostty, Chrome, 1Password, and `nix shell nixpkgs#xterm -c xterm -fa 'Noto Sans Mono CJK JP'` | Japanese input works in each, including the X11 app               |
| Unlock 1Password with the system password, then run `op vault list`, `ssh -T git@github.com`, and a signed commit       | Each one asks for approval and succeeds                           |
| Open a file and share the screen in Chrome                                                                              | The file chooser and the screen picker open                       |
| Connect an external display                                                                                             | It shows a workspace, and `Mod+Alt+arrow` moves the focus to it   |
| Press `Mod+Shift+2`, `Mod+^`, and `Mod+Shift+^`                                                                         | The window moves to workspace 2, then gets wider and taller       |
| Run `systemctl --user status xremap`                                                                                    | It is active and names the keyboards it remaps                    |
| Run `id` and `getfacl /dev/uinput`                                                                                      | `id` lists no `input` or `uinput`, and the ACL gives you `rw`     |
| Run `niri msg windows` with Ghostty open                                                                                | Ghostty's App ID is `com.mitchellh.ghostty`                       |
| In Chrome, Zed, and 1Password, press `Mod+C`, `Mod+V`, `Mod+X`, `Mod+A`, `Mod+Z`, `Mod+Shift+Z`, `Mod+S`, and `Mod+F`   | Each works like Command on the Mac                                |
| In Chrome and Zed, press `Mod+T`, `Mod+Shift+[`, `Mod+Shift+]`, `Mod+W`, and `Mod+Shift+T`                              | Tabs open, switch, close, and reopen                              |
| In Ghostty, copy text with `Mod+C` and paste it with `Mod+V`                                                            | The text is pasted                                                |
| In Ghostty, run `sleep 10` and press `Ctrl+Z`. Run `fg`, press `Ctrl+C`, then press `Ctrl+D`                            | `sleep` stops, resumes, and ends, and `Ctrl+D` ends the shell     |
| Press `CapsLock+C` during `sleep 10` in Ghostty, and `CapsLock+A` with Mozc on in Chrome                                | CapsLock works as `Ctrl`, with and without Mozc                   |
| In Chrome, press `Mod+Ctrl+T`, then `Mod+CapsLock+T`                                                                    | The column shows as tabs, then as before. No browser tab opens    |
| Suspend and resume, and replug a USB keyboard. Then press `Mod+C`, `Mod+V`, and `CapsLock+A` in Chrome                  | The app keys and CapsLock still work                              |
| Press `Mod+Alt+Escape`, then `Mod+C` and `CapsLock+A` in Chrome. Then run `systemctl --user start xremap`               | `Mod+C` stops copying until xremap starts. CapsLock stays `Ctrl`  |
| Open the launcher with `Mod+Space`, then press `Mod+V` and `Ctrl+V`                                                     | Only `Ctrl+V` pastes, because no window has the focus             |
| In Ghostty, run `systemctl --user set-environment NIRI_SOCKET=/none` and `systemctl --user restart xremap`              | xremap runs, but Niri does not answer it                          |
| Press `Mod+C` in Chrome, and `Mod+C` during `sleep 10` in Ghostty                                                       | Chrome copies nothing, and `sleep` keeps running                  |
| In Ghostty, run `systemctl --user import-environment NIRI_SOCKET` and `systemctl --user restart xremap`                 | `Mod+C` copies in Chrome again                                    |
| In Niri, press `Ctrl+Alt+F2` and type at the login prompt. Then press `Ctrl+Alt+F1`, and `Mod+C` in Chrome              | Typing works on both, and the app keys still work in Niri         |
| Log out, press `Ctrl+Alt+F2`, log in, and run `pgrep -a xremap`. Then log out there                                     | It prints nothing, because xremap stopped with Niri               |

## Roll back

Move from Plasma to Niri with a restart. `switch` would stop the login manager under the running session. Pin the Plasma system first, because the weekly cleanup keeps only one generation.

```sh
sudo ln -sfn "$(readlink -f /run/current-system)" /nix/var/nix/gcroots/plasma
nh os boot . -H i7920
```

If Niri does not start, choose the previous generation in the systemd-boot menu. To make Plasma the default again, run these commands from either system, then restart.

```sh
sudo nix-env -p /nix/var/nix/profiles/system --set "$(readlink -f /nix/var/nix/gcroots/plasma)"
sudo /nix/var/nix/gcroots/plasma/bin/switch-to-configuration boot
```

When every check passes, remove the pin with `sudo rm /nix/var/nix/gcroots/plasma`.

To keep Plasma, also revert the commits in this repository. Noctalia leaves files that Nix does not remove. Delete the `noctalia.css` import from `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css`, then delete `~/.config/niri`, `~/.config/ghostty/themes/noctalia`, and `~/.local/state/noctalia`.

Plasma kept the Wi-Fi passwords and the Chrome encryption key in KWallet, which Niri does not read. You may have to enter the Wi-Fi passwords and sign in to websites again.

## Go back to Windows only

If the menu does not start, choose "Windows Boot Manager" in the firmware boot menu. To remove NixOS, boot the Live USB, set `disk` and `backup` as in step 2, and check each number before you run these commands.

```sh
sudo dd if="$backup/esp.img" of=/dev/disk/by-partlabel/ESP bs=1M
sudo sgdisk -d <XBOOTLDR number> -d <nixos number> "$disk"
sudo efibootmgr -b <Linux Boot Manager number> -B
```

Then extend `C:` in Windows Disk Management.
