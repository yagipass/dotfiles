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
        arbitre = {
          enable = true;
          files = "^\\.github/workflows/";
          types = [ "yaml" ];
          package = self'.packages.arbitre;
          entry = lib.getExe self'.packages.arbitre;
        };
        shellcheck = {
          enable = true;
          excludes = [ "^\\.envrc$" ];
        };
        typos = {
          enable = true;
          settings.config.default.extend-words.arbitre = "arbitre";
        };
        gitleaks.enable = true;
      };
    };
}
