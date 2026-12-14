{
  flake.modules = {
    nixos.desktop = {
      programs.niri.enable = true;
      environment.sessionVariables.NIXOS_OZONE_WL = "1";
    };

    homeManager.desktop = {
      wayland = {
        systemd.target = "niri.service";
        windowManager.niri = {
          enable = true;
          systemd.enable = false;
          portalPackage = null;
          settings.debug.honor-xdg-activation-with-invalid-serial = { };
          extraConfig = builtins.readFile ./config.kdl;
        };
      };
    };
  };
}
