let
  settings = {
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
  };
in
{
  flake.modules = {
    darwin.macos =
      { lib, ... }:
      {
        nix.settings = settings // {
          use-xdg-base-directories = true;
        };

        environment.profiles = lib.mkOrder 850 [ "$HOME/.local/state/nix/profile" ];
      };

    nixos.base.nix = {
      inherit settings;
      optimise.automatic = true;
    };

    homeManager = {
      base =
        { config, ... }:
        {
          xdg.configFile."nix/nix.conf".text = ''
            !include ${config.xdg.configHome}/nix/access-tokens.conf
          '';
        };

      macos.nix.assumeXdg = true;
    };
  };
}
