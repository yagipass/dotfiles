{
  perSystem = { pkgs, lib, ... }: {
    packages = {
      zabrze = pkgs.callPackage ../../packages/zabrze/package.nix { };
      ite8291r3-ctl = pkgs.callPackage ../../packages/ite8291r3-ctl/package.nix { };
      gh-infra = pkgs.callPackage ../../packages/gh-infra/package.nix { };
      jactionlint = pkgs.callPackage ../../packages/jactionlint/package.nix { };
      redmine-cli = pkgs.callPackage ../../packages/redmine-cli/package.nix { };
      cccc = pkgs.callPackage ../../packages/cccc/package.nix { };
      caddy = pkgs.callPackage ../../packages/caddy/package.nix { };
      pnpm = pkgs.callPackage ../../packages/pnpm/package.nix { };
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      inherit (import ../../packages/node { inherit pkgs; }) chrome-devtools-mcp;
    };
  };
}
