{
  flake.modules.nixos.desktop = {
    console.useXkbConfig = true;
    services.xserver.xkb.options = "ctrl:nocaps";
  };
}
