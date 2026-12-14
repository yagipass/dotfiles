{
  flake.modules.nixos.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services.greetd = {
        enable = true;
        useTextGreeter = true;
        settings.default_session.command = lib.concatStringsSep " " [
          (lib.getExe pkgs.tuigreet)
          "--remember"
          "--asterisks"
          "--sessions"
          "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
        ];
      };
    };
}
