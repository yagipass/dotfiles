{ config, ... }:
{
  flake.modules.darwin.macos =
    { lib, ... }:

    {
      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        extra-substituters = [
          "https://cache.numtide.com"
          "https://verbatime.cachix.org"
          "https://ajmx.cachix.org"
          "https://nestodo.cachix.org"
          "https://yagipass.cachix.org"
        ];
        extra-trusted-public-keys = [
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "verbatime.cachix.org-1:Qqie2fyx4q6SYyjWuwmkr78fNAizxW1acBKeiAcHql8="
          "ajmx.cachix.org-1:GIHBWC7DAYdQHwsuTKF6ouPF0ziSXtxRcktMOr4xXMk="
          "nestodo.cachix.org-1:c0bWe2rKhDj4HFXF3aMyHzOCJ4Z6aoqYhOyW2XDpg1k="
          "yagipass.cachix.org-1:IDx7B73P4TC7rE854lIYEwy/gd73PV3KE51tIV0vXOc="
        ];
        use-xdg-base-directories = true;
      };

      nixpkgs.hostPlatform = "aarch64-darwin";

      environment.systemPath = lib.mkOrder 1100 [
        "/opt/homebrew/bin"
        "/opt/homebrew/sbin"
      ];

      environment.profiles = lib.mkOrder 850 [ "$HOME/.local/state/nix/profile" ];

      security.pam.services.sudo_local = {
        touchIdAuth = true;
        reattach = true;
      };

      system.defaults = {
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

        # No dedicated nix-darwin options exist for these.
        CustomUserPreferences = {
          "com.apple.dock" = {
            enterMissionControlByTopWindowDrag = false;
          };
          "com.superlogical.rex" = {
            "rex.developer-mode-enabled" = true;
            "Workspace.experiments.isAdvancedAppearanceEnabled" = true;
            "Workspace.experiments.usesNewQuickSwitcher" = true;
            "Workspace.prefersGeneratedTitles" = false;
            "Workspace.usesAdvancedCustomization" = true;
            "Workspace.windowTransparencyPercent" = 50;
          };
        };
      };

      system = {
        primaryUser = config.hosts.macos.username;
        stateVersion = 6;
      };
    };
}
