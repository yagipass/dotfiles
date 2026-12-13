{ inputs, ... }:
{
  imports = [ inputs.git-hooks-nix.flakeModule ];

  perSystem =
    {
      self',
      config,
      pkgs,
      lib,
      ...
    }:
    {
      pre-commit.settings.package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
        pkgs.pre-commit.override {
          dotnetCorePackages.sdk_8_0-source.meta.platforms = [ ];
        }
      );

      pre-commit.settings.hooks = {
        treefmt = {
          enable = true;
          package = config.treefmt.build.wrapper;
        };
        statix.enable = true;
        jactionlint = {
          enable = true;
          files = "^\\.github/workflows/";
          types = [ "yaml" ];
          package = self'.packages.jactionlint;
          entry = lib.getExe self'.packages.jactionlint;
        };
        shellcheck = {
          enable = true;
          excludes = [ "^\\.envrc$" ];
        };
        typos.enable = true;
        gitleaks.enable = true;
      };
    };
}
