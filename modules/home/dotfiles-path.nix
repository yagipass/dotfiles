{
  flake.modules.homeManager.base =
    { lib, ... }:
    {
      options.dotfilesPath = lib.mkOption {
        type = lib.types.str;
        description = "Absolute path of the dotfiles checkout.";
      };
    };
}
