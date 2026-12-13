{
  flake.modules.nixos.desktop =
    { config, lib, ... }:
    let
      inherit (config.services.xserver) xkb;
    in
    {
      services.desktopManager.plasma6.enable = true;
      services.displayManager.sddm.enable = true;

      environment.etc."xdg/kxkbrc".text = lib.generators.toINI { } {
        Layout = {
          Use = true;
          LayoutList = xkb.layout;
          VariantList = xkb.variant;
        };
      };
    };
}
