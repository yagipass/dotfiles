{ inputs, ... }:

{
  flake.modules = {
    nixos.desktop =
      { pkgs, ... }:
      {
        services = {
          upower.enable = true;
          power-profiles-daemon.enable = true;
        };

        xdg.icons.fallbackCursorThemes = [ "Adwaita" ];
        environment.systemPackages = [ pkgs.adwaita-icon-theme ];
      };

    homeManager.desktop =
      { pkgs, ... }:
      {
        imports = [ inputs.noctalia.homeModules.default ];

        home.packages = [ pkgs.adw-gtk3 ];

        systemd.user.services.noctalia.Unit.PartOf = [ "graphical-session.target" ];

        programs.noctalia = {
          enable = true;
          package = pkgs.noctalia;
          systemd.enable = true;

          settings = {
            shell = {
              launch_apps_as_systemd_services = true;
              polkit_agent = true;
              setup_wizard_enabled = false;
            };

            theme = {
              mode = "dark";
              templates.builtin_ids = [
                "ghostty"
                "gtk3"
                "gtk4"
                "niri"
              ];
            };

            lockscreen.lock_before_suspend = true;

            idle.behavior = {
              lock = {
                timeout = 600;
                action = "lock";
              };
              screen-off = {
                timeout = 660;
                action = "screen_off";
              };
            };
          };
        };
      };
  };
}
