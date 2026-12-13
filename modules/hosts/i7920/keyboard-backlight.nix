{
  flake.modules.nixos.i7920 =
    { lib, pkgs, ... }:
    let
      ite8291r3-ctl = pkgs.callPackage ../../../packages/ite8291r3-ctl/package.nix { };
    in
    {
      systemd.services.keyboard-backlight-off = {
        description = "Turn off the keyboard backlight";
        wantedBy = [
          "multi-user.target"
          "suspend.target"
        ];
        after = [ "suspend.target" ];
        startLimitBurst = 5;
        startLimitIntervalSec = 30;
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${lib.getExe ite8291r3-ctl} off";
          Restart = "on-failure";
          RestartSec = 1;
        };
      };
    };
}
