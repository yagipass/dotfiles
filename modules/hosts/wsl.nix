{
  config,
  inputs,
  lib,
  ...
}:

let
  inherit (config.flake) modules nixosConfigurations;
  hostSystem = "x86_64-linux";
  host = {
    username = "nixos";
    homeDirectory = "/home/nixos";
  };
in
{
  systems = [ hostSystem ];

  flake.nixosConfigurations.wsl = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      modules.nixos.base
      modules.nixos.wsl
      (
        { config, ... }:
        {
          inherit host;
          nixpkgs.hostPlatform = hostSystem;
          system.stateVersion = "26.05";
          home-manager.users.${host.username} = {
            home.stateVersion = "26.05";
            programs.zabrze.settings.abbrevs = lib.mkAfter [
              {
                name = "nixos-rebuild switch";
                abbr = "nixws";
                snippet = "sudo nixos-rebuild switch --flake ${config.host.dotfilesPath}#wsl";
              }
            ];
          };
        }
      )
    ];
  };

  perSystem =
    { system, ... }:
    {
      checks = lib.optionalAttrs (system == hostSystem) {
        wsl = nixosConfigurations.wsl.config.system.build.toplevel;
      };
    };
}
