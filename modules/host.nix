{ lib, ... }:

let
  host =
    { config, ... }:
    {
      options.host = {
        username = lib.mkOption { type = lib.types.str; };
        homeDirectory = lib.mkOption { type = lib.types.str; };
        dotfilesPath = lib.mkOption {
          type = lib.types.str;
          default = "${config.host.homeDirectory}/ghq/github.com/yagipass/dotfiles";
        };
      };
    };
in
{
  flake.modules = {
    darwin.macos =
      { config, ... }:
      {
        imports = [ host ];
        system.primaryUser = config.host.username;
      };

    nixos.base.imports = [ host ];

    homeManager.base =
      { config, ... }:
      {
        imports = [ host ];
        home = { inherit (config.host) username homeDirectory; };
      };
  };
}
