{
  config,
  inputs,
  ...
}:

let
  host = config.hosts.wsl;
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.wsl =
    { pkgs, ... }:
    {
      imports = [
        inputs.nixos-wsl.nixosModules.default
        inputs.home-manager.nixosModules.home-manager
      ];

      wsl = {
        enable = true;
        defaultUser = host.username;
      };

      nix = {
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          extra-substituters = [
            "https://cache.numtide.com"
            "https://verbatime.cachix.org"
            "https://ajmx.cachix.org"
            "https://nestodo.cachix.org"
            "https://yagipass.cachix.org"
          ];
          extra-trusted-public-keys = [
            "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
            "verbatime.cachix.org-1:Qqie2fyx4q6SYyjWuwmkr78fNAizxW1acBKeiAcHql8="
            "ajmx.cachix.org-1:GIHBWC7DAYdQHwsuTKF6ouPF0ziSXtxRcktMOr4xXMk="
            "nestodo.cachix.org-1:c0bWe2rKhDj4HFXF3aMyHzOCJ4Z6aoqYhOyW2XDpg1k="
            "yagipass.cachix.org-1:IDx7B73P4TC7rE854lIYEwy/gd73PV3KE51tIV0vXOc="
          ];
        };

        optimise.automatic = true;
      };

      i18n.defaultLocale = "ja_JP.UTF-8";
      time.timeZone = "Asia/Tokyo";

      programs = {
        nix-ld.enable = true;

        nh = {
          enable = true;
          flake = host.dotfilesPath;
          clean = {
            enable = true;
            dates = "weekly";
            extraArgs = "--keep-one";
          };
        };

        zsh.enable = true;
      };
      users.users.${host.username}.shell = pkgs.zsh;

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "hm-backup";
        users.${host.username} = {
          imports = [ homeManager.base ];
          inherit (host) dotfilesPath;
        };
      };

      system.stateVersion = "26.05";
    };
}
