{ inputs, ... }:

{
  flake.modules = {
    homeManager = {
      macos =
        { pkgs, ... }:

        {
          home.packages = with pkgs; [
            cyberduck
            keycastr
            drawio
            dbeaver-bin
            (callPackage ../packages/jdk-mission-control/package.nix { })
            inputs.nestodo.packages.${pkgs.stdenv.hostPlatform.system}.nestodo-desktop
          ];

          targets.darwin.copyApps = {
            enable = true;
            directory = "Applications/Home Manager Apps";
          };
        };

      desktop =
        { pkgs, ... }:
        {
          home.packages = [ pkgs.google-chrome ];
        };
    };

    nixos.desktop.nixpkgs.config.allowUnfreePackages = [ "google-chrome" ];
  };
}
