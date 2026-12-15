{
  flake.modules = {
    nixos.desktop =
      { pkgs, ... }:
      {
        hardware.uinput.enable = true;
        services.udev.packages = [
          (pkgs.writeTextFile {
            name = "xremap-udev-rules";
            text = ''
              KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess"
              SUBSYSTEM=="input", KERNEL=="event*", ENV{ID_INPUT_KEYBOARD}=="1", TAG+="uaccess"
            '';
            destination = "/etc/udev/rules.d/70-xremap.rules";
          })
        ];
      };

    homeManager.desktop =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        xremap = lib.getExe pkgs.xremap.niri;
        configFile = pkgs.runCommand "xremap.yml" { } ''
          ${xremap} --validate-config ${./config.yml}
          cp ${./config.yml} $out
        '';
      in
      {
        systemd.user.services.xremap = {
          Unit = {
            Description = "Map the Mod app keys to Ctrl";
            BindsTo = [ config.wayland.systemd.target ];
            After = [ config.wayland.systemd.target ];
          };
          Service = {
            ExecStart = "${xremap} --watch=device --no-window-logging --allow-launch=false ${configFile}";
            Restart = "on-failure";
          };
          Install.WantedBy = [ config.wayland.systemd.target ];
        };
      };
  };
}
