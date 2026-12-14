{
  flake.modules.nixos = {
    base = {
      i18n.defaultLocale = "ja_JP.UTF-8";
      time.timeZone = "Asia/Tokyo";
    };

    desktop =
      { config, pkgs, ... }:
      let
        inherit (config.services.xserver.xkb) layout;
      in
      {
        i18n.inputMethod = {
          enable = true;
          type = "fcitx5";
          fcitx5 = {
            waylandFrontend = true;
            addons = [ pkgs.fcitx5-mozc ];
            settings.addons.classicui.globalSection.UseDarkTheme = "True";
            settings.inputMethod = {
              GroupOrder."0" = "Default";
              "Groups/0" = {
                Name = "Default";
                "Default Layout" = layout;
                DefaultIM = "mozc";
              };
              "Groups/0/Items/0".Name = "keyboard-${layout}";
              "Groups/0/Items/1".Name = "mozc";
            };
          };
        };
      };
  };
}
