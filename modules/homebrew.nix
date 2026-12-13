{
  flake.modules.darwin.macos =
    { config, lib, ... }:

    {
      environment.systemPath = lib.mkOrder 1100 [
        "/opt/homebrew/bin"
        "/opt/homebrew/sbin"
      ];

      homebrew = {
        enable = true;

        onActivation = {
          cleanup = "zap";
          extraFlags = [ "--force-cleanup" ];
          extraEnv.XDG_CONFIG_HOME = "${config.system.primaryUserHome}/.config";
        };

        casks = [
          "adobe-acrobat-reader"
          "android-studio"
          "beyond-compare"
          "chatgpt"
          "docker-desktop"
          "eclipse-rcp"
          "google-chrome"
          "google-chrome@beta"
          "intune-company-portal"
          "microsoft-office-businesspro"
          "obsidian"
          "slack"
          "tailscale-app"
          "visual-studio-code"
          "zoom"
        ];
      };
    };
}
