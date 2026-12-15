{
  flake.modules.nixos.i7920 =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      noctalia = config.home-manager.users.${config.host.username}.programs.noctalia.package;
      power-mode = pkgs.writeShellApplication {
        name = "power-mode";
        runtimeInputs = [
          config.programs.niri.package
          noctalia
          config.systemd.package
          pkgs.util-linux
        ];
        text = builtins.readFile ./power-mode.sh;
      };
      exe = lib.getExe power-mode;
    in
    {
      home-manager.users.${config.host.username}.programs.noctalia.settings.hooks = {
        started = "${exe} --force";
        battery_charging = exe;
        battery_discharging = exe;
        battery_plugged = exe;
      };
    };
}
