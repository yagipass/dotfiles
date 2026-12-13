{ inputs, ... }:

let
  shared =
    pkgs: with pkgs; [
      drawio
      dbeaver-bin
    ];
in
{
  flake.modules = {
    homeManager = {
      macos =
        { pkgs, ... }:

        {
          home.packages =
            with pkgs;
            [
              cyberduck
              keycastr
            ]
            ++ shared pkgs
            ++ [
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
          home.packages = shared pkgs ++ [ pkgs.google-chrome ];
        };
    };

    nixos.desktop.nixpkgs.config.allowUnfreePackages = [ "google-chrome" ];
  };
}
