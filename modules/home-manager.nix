{ config, inputs, ... }:

let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules = {
    nixos.base =
      { config, ... }:
      {
        imports = [ inputs.home-manager.nixosModules.home-manager ];

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "hm-backup";
          users.${config.host.username} = {
            imports = [ homeManager.base ];
            inherit (config) host;
          };
        };
      };

    homeManager.base =
      { lib, ... }:
      {
        home.sessionPath = lib.mkBefore [
          "$HOME/.local/bin"
        ];

        xdg.enable = true;

        programs.home-manager.enable = true;
      };
  };
}
