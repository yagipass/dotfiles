{
  flake.modules.nixos.i7920 =
    { config, ... }:
    {
      services.howdy = {
        enable = true;
        settings.video.device_path = "/dev/video2";
      };

      security.pam = {
        howdy.enable = false;
        services.login.howdy = {
          enable = true;
          control = "sufficient";
        };
      };

      home-manager.users.${config.host.username}.programs.noctalia.settings.lockscreen.allow_empty_password =
        true;
    };
}
