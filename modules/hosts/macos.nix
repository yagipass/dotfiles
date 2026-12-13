{
  config,
  inputs,
  lib,
  withSystem,
  ...
}:

let
  inherit (config.flake) modules homeConfigurations darwinConfigurations;
  hostSystem = "aarch64-darwin";
  host = {
    username = "miyagi";
    homeDirectory = "/Users/miyagi";
  };
in
{
  systems = [ hostSystem ];

  flake = {
    darwinConfigurations.macos = inputs.nix-darwin.lib.darwinSystem {
      modules = [
        modules.darwin.macos
        {
          inherit host;
          nixpkgs.hostPlatform = hostSystem;
          system.stateVersion = 6;
        }
      ];
    };

    homeConfigurations.default = withSystem hostSystem (
      { pkgs, ... }:
      inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          modules.homeManager.base
          modules.homeManager.macos
          (
            { config, ... }:
            {
              inherit host;
              home.stateVersion = "26.05";
              programs.zabrze.settings.abbrevs = lib.mkAfter [
                {
                  name = "home-manager switch";
                  abbr = "nixhs";
                  snippet = "home-manager switch --flake ${config.host.dotfilesPath}#default";
                }
                {
                  name = "darwin-rebuild switch";
                  abbr = "nixds";
                  snippet = "sudo darwin-rebuild switch --flake ${config.host.dotfilesPath}#macos";
                }
              ];
            }
          )
        ];
      }
    );
  };

  perSystem =
    { system, ... }:
    {
      checks = lib.optionalAttrs (system == hostSystem) {
        home = homeConfigurations.default.activationPackage;
        darwin = darwinConfigurations.macos.system;
      };
    };
}
