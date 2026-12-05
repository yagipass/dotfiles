{
  lib,
  pkgs,
  isDarwin,
  ...
}:

{
  home.packages =
    if isDarwin then
      [ pkgs._1password-cli ]
    else
      [ (pkgs.writeShellScriptBin "op" ''exec op.exe "$@"'') ];
}
// lib.optionalAttrs isDarwin {
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "1password-cli" ];

  xdg.configFile."1Password/ssh/agent.toml".text = ''
    [[ssh-keys]]
    item = "git-personal-signing-key"
    vault = "dotfiles"

    [[ssh-keys]]
    item = "OCI-ampare-vm-key"
    vault = "dotfiles"
  '';

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      IdentityAgent = ''"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"'';
      KexAlgorithms = "^mlkem768x25519-sha256";
    };
  };
}
