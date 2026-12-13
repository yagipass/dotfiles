{
  flake.modules.darwin.macos.system.defaults = {
    NSGlobalDomain = {
      NSAutomaticCapitalizationEnabled = false;
      AppleInterfaceStyle = "Dark";
    };
    dock = {
      autohide = true;
      autohide-delay = 3.0;
      orientation = "left";
      show-process-indicators = true;
      show-recents = false;
      mru-spaces = false;
      wvous-br-corner = 1;
    };
    finder = {
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;
      FXDefaultSearchScope = "SCcf"; # search the current folder
      ShowPathbar = true;
      FXEnableExtensionChangeWarning = false;
      FXPreferredViewStyle = "Nlsv"; # list view
    };

    # No dedicated nix-darwin option exists for this.
    CustomUserPreferences."com.apple.dock".enterMissionControlByTopWindowDrag = false;
  };
}
