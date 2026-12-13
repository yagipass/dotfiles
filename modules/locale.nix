{
  flake.modules.nixos.base = {
    i18n.defaultLocale = "ja_JP.UTF-8";
    time.timeZone = "Asia/Tokyo";
  };
}
