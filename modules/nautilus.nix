{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.nautilus ];
      services.gvfs.enable = true;
    };
}
