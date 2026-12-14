{
  flake.modules.nixos.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.services.xserver) xkb;
    in
    {
      services = {
        desktopManager.plasma6.enable = true;
        displayManager.sddm.enable = true;
        orca.enable = false;
      };

      programs.kde-pim.enable = false;

      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        elisa
        konsole
        plasma-keyboard
        qrca
      ];

      environment.etc = {
        "xdg/kdeglobals".text = lib.generators.toINI { } {
          General = {
            TerminalApplication = "ghostty";
            TerminalService = "com.mitchellh.ghostty.desktop";
          };
        };

        "xdg/kxkbrc".text = lib.generators.toINI { } {
          Layout = {
            Use = true;
            LayoutList = xkb.layout;
            VariantList = xkb.variant;
          };
        };
      };
    };
}
