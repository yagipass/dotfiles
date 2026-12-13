{
  flake.modules.homeManager.darwin =
    { config, ... }:

    {
      programs.nh = {
        enable = true;
        flake = config.dotfilesPath;
      };
    };
}
