{
  flake.modules.nixos = {
    base = {
      i18n.defaultLocale = "ja_JP.UTF-8";
      time.timeZone = "Asia/Tokyo";
    };

    desktop =
      { pkgs, ... }:
      {
        i18n.inputMethod = {
          enable = true;
          type = "fcitx5";
          fcitx5 = {
            waylandFrontend = true;
            addons = [ pkgs.fcitx5-mozc ];
          };
        };
      };
  };
}
