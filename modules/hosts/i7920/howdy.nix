{
  flake.modules.nixos.i7920 =
    { config, ... }:
    {
      services.howdy = {
        enable = true;
        settings.video.device_path = "/dev/v4l/by-path/pci-0000:00:14.0-usb-0:13:1.2-video-index0";
      };

      security.pam = {
        howdy.enable = false;
        services.login.howdy = {
          enable = true;
          control = "sufficient";
        };
      };

      users.groups.howdy = { };
      users.users.${config.host.username}.extraGroups = [ "howdy" ];

      systemd.tmpfiles.settings.howdy."/var/lib/howdy/models".d = {
        user = "root";
        group = "howdy";
        mode = "0710";
      };

      home-manager.users.${config.host.username}.programs.noctalia.settings.lockscreen.allow_empty_password =
        true;
    };
}
