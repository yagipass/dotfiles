{
  config,
  lib,
  username,
  homeDirectory,
  isDarwin,
  ...
}:

{
  imports = [ ./packages.nix ];

  home = {
    inherit username homeDirectory;
    stateVersion = "26.05";
  };

  home.sessionPath = lib.mkBefore [
    "$HOME/.local/bin"
  ];

  xdg.enable = true;

  nix.assumeXdg = isDarwin;

  xdg.configFile."nix/nix.conf".text = ''
    !include ${config.xdg.configHome}/nix/access-tokens.conf
  '';

  programs.home-manager.enable = true;

}
