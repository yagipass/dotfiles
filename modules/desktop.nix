{ config, ... }:

let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.desktop =
    { config, ... }:
    {
      networking.networkmanager.enable = true;
      security.rtkit.enable = true;

      users.users.${config.host.username} = {
        isNormalUser = true;
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
      };

      home-manager.users.${config.host.username}.imports = [ homeManager.desktop ];
    };
}
