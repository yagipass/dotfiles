{ config, inputs, ... }:
{
  perSystem =
    {
      self',
      pkgs,
      lib,
      ...
    }:
    {
      checks = {
        gitleaks =
          pkgs.runCommand "gitleaks"
            {
              nativeBuildInputs = [ pkgs.gitleaks ];
            }
            ''
              gitleaks dir ${inputs.self} --no-banner --redact
              touch $out
            '';
        inherit (self'.packages)
          zabrze
          gh-infra
          jactionlint
          redmine-cli
          cccc
          pnpm
          ;
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        inherit (self'.packages) chrome-devtools-mcp caddy;
        home = config.flake.homeConfigurations.default.activationPackage;
        darwin = config.flake.darwinConfigurations.macos.system;
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        wsl = config.flake.nixosConfigurations.wsl.config.system.build.toplevel;
      };
    };
}
