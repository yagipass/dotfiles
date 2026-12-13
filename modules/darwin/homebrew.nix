{
  flake.modules.darwin.macos =
    { config, ... }:

    {
      homebrew = {
        enable = true;

        onActivation = {
          cleanup = "zap";
          extraFlags = [ "--force-cleanup" ];
          extraEnv.XDG_CONFIG_HOME = "${config.system.primaryUserHome}/.config";
        };

        brews = [
        ];

        casks = [
          "1password"
          "adobe-acrobat-reader"
          "android-studio"
          "beyond-compare"
          "chatgpt"
          "docker-desktop"
          "eclipse-rcp"
          "ghostty"
          "google-chrome"
          "google-chrome@beta"
          "intune-company-portal"
          "karabiner-elements"
          "microsoft-office-businesspro"
          "obsidian"
          "rex-app"
          "slack"
          "tailscale-app"
          "vicinae"
          "visual-studio-code"
          "zoom"
        ];
      };
    };
}
