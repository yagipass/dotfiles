# i7920

NixOS on a Mouse Computer laptop, dual-booted with Windows from one NVMe SSD.

The configuration finds its partitions by GPT name, so it holds no disk IDs.

| GPT name   | Mount point | Contents                                        |
| ---------- | ----------- | ----------------------------------------------- |
| `ESP`      | `/efi`      | The existing Windows ESP, shared, not formatted |
| `XBOOTLDR` | `/boot`     | NixOS kernels and initrds, new, 1 GiB, FAT32    |
| `nixos`    | `/`         | New, ext4                                       |

## 1. Prepare Windows

1. Back up the data, and save the BitLocker recovery key if `manage-bde -status` reports encryption.
2. Turn off Fast Startup in "Power Options → Choose what the power buttons do".
3. Shrink `C:` in Disk Management and leave the space unallocated.
4. Turn off Secure Boot in the firmware setup. This configuration does not sign its boot files.

## 2. Check the machine

Boot the NixOS Live USB in UEFI mode and run these commands. They change nothing.

```sh
ls /sys/firmware/efi/efivars | head -n 1
lsblk -o NAME,SIZE,FSTYPE,PARTTYPENAME,PARTLABEL
sudo sgdisk -p /dev/nvme0n1
lspci -D -nn -d ::03xx
sudo nixos-generate-config --no-filesystems --show-hardware-config
```

Compare the results with `default.nix` before going on.

- The first command must print a file name. If it fails, the USB was booted in legacy mode.
- The disk must be `/dev/nvme0n1` with one EFI System partition. Note its number.
- The GPUs must be at `0000:00:02.0` and `0000:01:00.0`.
- Add any `boot.initrd.availableKernelModules`, `boot.kernelModules`, or `boot.extraModulePackages` that the last command prints.

## 3. Partition and mount

Replace `<N>` with the number of the EFI System partition. The first command renames it and keeps its contents.

```sh
sudo sgdisk -c <N>:ESP /dev/nvme0n1
sudo sgdisk -n 0:0:+1G -t 0:ea00 -c 0:XBOOTLDR /dev/nvme0n1
sudo sgdisk -n 0:0:0 -t 0:8300 -c 0:nixos /dev/nvme0n1
sudo partprobe /dev/nvme0n1 && sudo udevadm settle
lsblk -o NAME,SIZE,FSTYPE,PARTLABEL
```

Continue only if `XBOOTLDR` and `nixos` are new, empty partitions. The next commands erase both.

```sh
sudo mkfs.fat -F 32 /dev/disk/by-partlabel/XBOOTLDR
sudo mkfs.ext4 /dev/disk/by-partlabel/nixos
sudo mount /dev/disk/by-partlabel/nixos /mnt
sudo mount --mkdir -o umask=0077 /dev/disk/by-partlabel/XBOOTLDR /mnt/boot
sudo mount --mkdir -o umask=0077 /dev/disk/by-partlabel/ESP /mnt/efi
df -h /mnt/efi
```

## 4. Install

```sh
export NIX_CONFIG='experimental-features = nix-command flakes'
repo=/mnt/home/miyagi/ghq/github.com/yagipass/dotfiles
sudo --preserve-env=NIX_CONFIG nix run nixpkgs#git -- clone https://github.com/yagipass/dotfiles.git "$repo"
sudo --preserve-env=NIX_CONFIG nixos-install --flake "$repo#i7920"
sudo nixos-enter --root /mnt -c 'chown -R miyagi:users /home/miyagi && passwd miyagi'
```

Reboot and choose NixOS or Windows in the systemd-boot menu.

## 5. After the first boot

1. Check that both systems are listed and that the NVIDIA driver works.

   ```sh
   sudo bootctl list
   nvidia-smi
   nix shell nixpkgs#mesa-demos -c nvidia-offload glxinfo -B
   ```

2. In 1Password, enable "Settings → Developer → Integrate with 1Password CLI" and "Use the SSH agent", then run `just secrets` in the checkout.

The hardware clock is kept in local time, as Windows expects.
