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
              branch = "legacy_580";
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
