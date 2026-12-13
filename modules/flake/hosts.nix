{
  config,
  inputs,
  lib,
  withSystem,
  ...
}:

let
  inherit (config) hosts;
  inherit (config.flake) modules;
in
{
  imports = [
    inputs.flake-parts.flakeModules.modules
    inputs.home-manager.flakeModules.home-manager
    inputs.nix-darwin.flakeModules.default
  ];

  options.hosts = lib.mkOption {
    type = lib.types.lazyAttrsOf (
      lib.types.submodule (
        { config, ... }:
        {
          options = {
            system = lib.mkOption { type = lib.types.str; };
            username = lib.mkOption { type = lib.types.str; };
            homeDirectory = lib.mkOption { type = lib.types.str; };
            dotfilesPath = lib.mkOption {
              type = lib.types.str;
              default = "${config.homeDirectory}/ghq/github.com/yagipass/dotfiles";
            };
          };
        }
      )
    );
  };

  config = {
    hosts = {
      macos = {
        system = "aarch64-darwin";
        username = "miyagi";
        homeDirectory = "/Users/miyagi";
      };
      wsl = {
        system = "x86_64-linux";
        username = "nixos";
        homeDirectory = "/home/nixos";
      };
    };

    systems = lib.mapAttrsToList (_: host: host.system) hosts;

    flake = {
      homeConfigurations.default = withSystem hosts.macos.system (
        { pkgs, ... }:
        inputs.home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            modules.homeManager.base
            modules.homeManager.darwin
            {
              home = { inherit (hosts.macos) username homeDirectory; };
              inherit (hosts.macos) dotfilesPath;
            }
          ];
        }
      );
      darwinConfigurations.macos = inputs.nix-darwin.lib.darwinSystem {
        inherit (hosts.macos) system;
        modules = [ modules.darwin.macos ];
      };
      nixosConfigurations.wsl = inputs.nixpkgs.lib.nixosSystem {
        inherit (hosts.wsl) system;
        modules = [ modules.nixos.wsl ];
      };
    };
  };
}
