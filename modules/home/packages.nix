{ inputs, ... }:
{
  flake.modules.homeManager.base =
    {
      lib,
      pkgs,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) system isDarwin;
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
          inputs.verbatime.packages.${system}.vbtm
          inputs.ajmx.packages.${system}.ajmx
          inputs.nestodo.packages.${system}.nestodo
          (pkgs.callPackage ../../packages/redmine-cli/package.nix { })
        ]
        ++ lib.optionals isDarwin [
          inputs.llm-agents.packages.${system}.agent-desktop
          (pkgs.callPackage ../../packages/cccc/package.nix { })
        ];
    };
}
