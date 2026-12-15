{
  flake.modules.nixos.i7920 =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      power-mode = pkgs.writeShellApplication {
        name = "power-mode";
        runtimeInputs = [
          config.programs.niri.package
          config.services.power-profiles-daemon.package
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
