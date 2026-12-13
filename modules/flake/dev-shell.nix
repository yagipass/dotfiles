{
  perSystem = { config, pkgs, ... }: {
    devShells.default = pkgs.mkShellNoCC {
      packages = [
        pkgs.just
        pkgs.bun
        pkgs.nodejs
        (pkgs.nix-update.override { nix = pkgs.nixVersions.nix_2_34; })
        pkgs.nix-init
      ]
      ++ config.pre-commit.settings.enabledPackages;
      shellHook = config.pre-commit.shellHook;
    };
  };
}
