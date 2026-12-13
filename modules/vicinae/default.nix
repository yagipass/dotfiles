{
  flake.modules = {
    darwin.macos = {
      homebrew.casks = [ "vicinae" ];
    };

    homeManager.macos = {
      xdg.configFile."vicinae/settings.json" = {
        source = ./settings.json;
        force = true;
      };

      xdg.dataFile."vicinae/scripts/new-finder-window.sh" = {
        source = ./new-finder-window.sh;
        executable = true;
      };
    };
  };
}
