{
  lib,
  pkgs,
  llmAgents,
  vbtm,
  ajmx,
  nestodo,
  isDarwin,
  ...
}:

let
  sharedModules = [
    ./1password.nix
    ./agent-skills.nix
    ./atuin.nix
    ./aws.nix
    ./ccusage.nix
    ./cf.nix
    ./claude
    ./codex
    ./direnv.nix
    ./fzf.nix
    ./git.nix
    ./go.nix
    ./herdr
    ./java.nix
    ./javascript.nix
    ./rust.nix
    ./starship.nix
    ./vim.nix
    ./zabrze.nix
    ./zoxide.nix
    ./zsh.nix
  ];
  darwinModules = [
    ./chrome-devtools-mcp.nix
    ./ghostty.nix
    ./gui-apps.nix
    ./karabiner
    ./nh.nix
    ./omniwm
    ./rex
    ./vicinae
  ];
in
{
  imports = sharedModules ++ lib.optionals isDarwin darwinModules;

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
      vbtm
      ajmx
      nestodo
      (pkgs.callPackage ../../packages/redmine-cli/package.nix { })
    ]
    ++ lib.optionals isDarwin [
      llmAgents.agent-desktop
      (pkgs.callPackage ../../packages/cccc/package.nix { })
    ];
}
