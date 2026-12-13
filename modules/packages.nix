{ inputs, ... }:
{
  flake.modules.homeManager = {
    base =
      { pkgs, ... }:
      let
        inherit (pkgs.stdenv.hostPlatform) system;
      in
      {
        home.packages =
          with pkgs;
          [
            gnupg
            curl
            ffmpeg
            jq
            nkf
            _7zz
            ripgrep
            eza
            bat
            fd
            ast-grep
            pandoc
            dust
            bottom
          ]
          ++ [
            inputs.ajmx.packages.${system}.ajmx
            inputs.nestodo.packages.${system}.nestodo
            (pkgs.callPackage ../packages/redmine-cli/package.nix { })
          ];
      };

    macos =
      { pkgs, ... }:
      {
        home.packages = [
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.agent-desktop
          (pkgs.callPackage ../packages/cccc/package.nix { })
        ];
      };
  };
}
