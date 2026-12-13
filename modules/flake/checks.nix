{ inputs, ... }:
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
          ite8291r3-ctl
          gh-infra
          jactionlint
          redmine-cli
          cccc
          pnpm
          ;
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        inherit (self'.packages) chrome-devtools-mcp caddy;
      };
    };
}
