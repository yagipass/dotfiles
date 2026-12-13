{
  flake.modules = {
    darwin.macos.homebrew.casks = [ "1password" ];

    homeManager = {
      macos =
        { lib, pkgs, ... }:
        {
          home.packages = [ pkgs._1password-cli ];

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

          programs.git.signing.signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
        };

      wsl =
        { pkgs, ... }:
        {
          home.packages = [ (pkgs.writeShellScriptBin "op" ''exec op.exe "$@"'') ];

          programs.git.signing.signer = "${pkgs.writeShellScript "op-ssh-sign" ''exec op-ssh-sign-wsl.exe "$@"''}";
        };
    };
  };
}
