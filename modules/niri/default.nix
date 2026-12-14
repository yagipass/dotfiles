{
  flake.modules = {
    nixos.desktop = {
      programs.niri.enable = true;
      environment.sessionVariables.NIXOS_OZONE_WL = "1";
      services.logind.settings.Login = {
        HandleLidSwitch = "suspend";
        HandleLidSwitchDocked = "ignore";
        HandlePowerKey = "suspend";
      };
    };

    homeManager.desktop = {
      wayland = {
        systemd.target = "niri.service";
        windowManager.niri = {
          enable = true;
          systemd.enable = false;
          portalPackage = null;
          # Without this, clicking a Ghostty notification does not focus its window.
          settings.debug.honor-xdg-activation-with-invalid-serial = { };
          extraConfig = builtins.readFile ./config.kdl;
        };
      };
    };
  };
}
