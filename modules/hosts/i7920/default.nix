{
  config,
  inputs,
  lib,
  ...
}:

let
  inherit (config.flake) modules;
  hostSystem = "x86_64-linux";
  host = {
    username = "yagipass";
    homeDirectory = "/home/yagipass";
  };
  vfatOptions = [
    "fmask=0077"
    "dmask=0077"
  ];
in
{
  systems = [ hostSystem ];

  flake.nixosConfigurations.i7920 = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      modules.nixos.base
      modules.nixos.desktop
      modules.nixos.i7920
      (
        { config, ... }:
        let
          inherit (config.boot.kernelPackages) nvidiaPackages;
        in
        {
          inherit host;
          networking.hostName = "i7920";
          nixpkgs.hostPlatform = hostSystem;
          system.stateVersion = "26.11";

          boot = {
            initrd.availableKernelModules = [
              "xhci_pci"
              "ahci"
              "nvme"
              "usbhid"
              "usb_storage"
              "sd_mod"
              "rtsx_usb_sdmmc"
            ];
            kernelModules = [ "kvm-intel" ];
            loader = {
              efi = {
                canTouchEfiVariables = true;
                efiSysMountPoint = "/efi";
              };
              systemd-boot = {
                enable = true;
                xbootldrMountPoint = "/boot";
                configurationLimit = 10;
              };
            };
          };

          time.hardwareClockInLocalTime = true;

          fileSystems = {
            "/" = {
              device = "/dev/disk/by-partlabel/nixos";
              fsType = "ext4";
            };
            "/boot" = {
              device = "/dev/disk/by-partlabel/XBOOTLDR";
              fsType = "vfat";
              options = vfatOptions;
            };
            "/efi" = {
              device = "/dev/disk/by-partlabel/ESP";
              fsType = "vfat";
              options = vfatOptions;
            };
          };

          hardware = {
            enableRedistributableFirmware = true;
            cpu.intel.updateMicrocode = true;
            nvidia = {
              # GTX 1060 (Pascal) is supported only up to the R580 branch.
              # nixpkgs' legacy_580 is still 580.196.07, which is affected by
              # CVE-2026-65152 (fixed in 580.196.11), so build that release here.
              # nvidia-settings and nvidia-persistenced have no 580.196.11 tag,
              # so they stay at 580.196.07.
              # Go back to `branch = "legacy_580";` once nixpkgs ships 580.196.11.
              package = nvidiaPackages.mkDriver {
                version = "580.196.11";
                sha256_64bit = "sha256-/8mehS0xzA0B0kajU3TI/xgDW0rbMo6tTNBu+HjaxX4=";
                openSha256 = "sha256-A2N5vzN2ytANW/XN7JxdnGeGK3hl/TTJTwr7NdUPg+E=";
                settingsVersion = "580.196.07";
                settingsSha256 = "sha256-j7ENxh4VYIirMJSVVs2ei+NQULW5an8s4VQEwhVAqhc=";
                persistencedVersion = "580.196.07";
                persistencedSha256 = "sha256-s7nI5BlnUwwPVoDjdete6B2wjDcoVgDd0UK9aZBrk00=";
              };
              open = false;
              prime = {
                offload = {
                  enable = true;
                  enableOffloadCmd = true;
                };
                intelBusId = "PCI:0:2:0";
                nvidiaBusId = "PCI:1:0:0";
              };
            };
          };

          warnings = lib.optional (lib.versionAtLeast nvidiaPackages.legacy_580.version "580.196.11") ''
            i7920: nixpkgs legacy_580 is now ${nvidiaPackages.legacy_580.version}.
            Drop the mkDriver override and use branch = "legacy_580" again.
          '';

          services.xserver = {
            videoDrivers = [ "nvidia" ];
            xkb.layout = "jp";
          };

          nixpkgs.config.allowUnfreePackages = [
            "nvidia-x11"
            "nvidia-kernel-modules"
            "nvidia-settings"
          ];

          home-manager.users.${host.username} = {
            home.stateVersion = "26.11";
            wayland.windowManager.niri.settings.debug.render-drm-device =
              "/dev/dri/by-path/pci-0000:00:02.0-render";
            programs.zabrze.settings.abbrevs = lib.mkAfter [
              {
                name = "nixos-rebuild switch";
                abbr = "nixns";
                snippet = "sudo nixos-rebuild switch --flake ${config.host.dotfilesPath}#i7920";
              }
            ];
          };
        }
      )
    ];
  };
}
