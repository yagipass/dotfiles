let
  agentToml = ''
    [[ssh-keys]]
    item = "git-personal-signing-key"
    vault = "dotfiles"

    [[ssh-keys]]
    item = "OCI-ampare-vm-key"
    vault = "dotfiles"
  '';

  sshSettings = identityAgent: {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings."*" = {
        IdentityAgent = identityAgent;
        KexAlgorithms = "^mlkem768x25519-sha256";
      };
    };
  };
in
{
  flake.modules = {
    darwin.macos.homebrew.casks = [ "1password" ];

    nixos.desktop =
      { config, ... }:
      {
        services.gnome.gcr-ssh-agent.enable = false;

        programs._1password.enable = true;
        programs._1password-gui = {
          enable = true;
          polkitPolicyOwners = [ config.host.username ];
        };

        nixpkgs.config.allowUnfreePackages = [
          "1password"
          "1password-cli"
        ];
      };

    homeManager = {
      macos =
        { pkgs, ... }:
        {
          imports = [
            (sshSettings ''"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"'')
          ];

          home.packages = [ pkgs._1password-cli ];

          nixpkgs.config.allowUnfreePackages = [ "1password-cli" ];

          xdg.configFile."1Password/ssh/agent.toml".text = agentToml;

          programs.git.signing.signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
        };

      desktop = {
        imports = [ (sshSettings "~/.1password/agent.sock") ];

        xdg.configFile."1Password/ssh/agent.toml".text = agentToml;

        programs.git.signing.signer = "/run/current-system/sw/bin/op-ssh-sign";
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
