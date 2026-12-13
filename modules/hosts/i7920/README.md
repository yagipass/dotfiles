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

| Information              | Expected                                                                                   |
| ------------------------ | ------------------------------------------------------------------------------------------ |
| `fw_platform_size`       | `64`. An error means that the USB drive was booted in legacy mode                          |
| Secure Boot              | Disabled                                                                                   |
| Disk                     | `/dev/nvme0n1` is the SN520, with one EFI System partition and about 250 GiB free          |
| GPUs                     | Intel at `0000:00:02.0` and NVIDIA at `0000:01:00.0`                                       |
| Network                  | The Wi-Fi and Ethernet devices each show `Kernel driver in use`                            |
| Generated kernel modules | Note every `availableKernelModules`, `kernelModules`, and `extraModulePackages` for step 5 |

These are still unknown and decide later changes to `default.nix`:

| Information                            | Decides                                              |
| -------------------------------------- | ---------------------------------------------------- |
| Bluetooth adapter in `lsusb`           | Whether it needs extra firmware                      |
| Sound cards                            | Whether the speakers and microphone need extra setup |
| Input devices                          | Fn keys and keyboard backlight                       |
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

2. Add the kernel modules from step 2 that `default.nix` does not set yet, and commit them after the first boot.

   ```sh
   sudo nano "$repo/modules/hosts/i7920/default.nix"
   ```

3. Install, then set the user password.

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

3. Choose Fcitx 5 in "System Settings → Keyboard → Virtual Keyboard" to type Japanese.
4. In 1Password, enable "Settings → Developer → Integrate with 1Password CLI" and "Use the SSH agent", then run `just secrets` in the checkout.

The hardware clock is kept in local time, as Windows expects.

## Go back to Windows only

If the menu does not start, choose "Windows Boot Manager" in the firmware boot menu. To remove NixOS, boot the Live USB, set `disk` and `backup` as in step 2, and check each number before you run these commands.

```sh
sudo dd if="$backup/esp.img" of=/dev/disk/by-partlabel/ESP bs=1M
sudo sgdisk -d <XBOOTLDR number> -d <nixos number> "$disk"
sudo efibootmgr -b <Linux Boot Manager number> -B
```

Then extend `C:` in Windows Disk Management.
