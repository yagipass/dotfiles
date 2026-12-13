{
  flake.modules = {
    darwin.macos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        launchd.daemons.nh-clean = {
          command = "${lib.getExe pkgs.nh} clean all --keep-one";
          path = [ config.nix.package ];
          serviceConfig.StartCalendarInterval = [
            {
              Weekday = 1;
              Hour = 0;
              Minute = 0;
            }
          ];
        };
      };

    nixos.base =
      { config, ... }:
      {
        programs.nh = {
          enable = true;
          flake = config.host.dotfilesPath;
          clean = {
            enable = true;
            dates = "weekly";
            extraArgs = "--keep-one";
          };
        };
      };

    homeManager.macos =
      { config, ... }:
      {
        programs.nh = {
          enable = true;
          flake = config.host.dotfilesPath;
        };
      };
  };
}
