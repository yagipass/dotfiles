{ config, inputs, ... }:

let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.wsl =
    { config, ... }:
    {
      imports = [ inputs.nixos-wsl.nixosModules.default ];

      wsl = {
        enable = true;
        defaultUser = config.host.username;
      };

      home-manager.users.${config.host.username}.imports = [ homeManager.wsl ];
    };
}
