{
  flake.modules.homeManager.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:

    {
      home.stateVersion = "26.05";

      home.sessionPath = lib.mkBefore [
        "$HOME/.local/bin"
      ];

      xdg.enable = true;

      nix.assumeXdg = pkgs.stdenv.hostPlatform.isDarwin;

      xdg.configFile."nix/nix.conf".text = ''
        !include ${config.xdg.configHome}/nix/access-tokens.conf
      '';

      programs.home-manager.enable = true;

    };
}
