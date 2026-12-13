{
  flake.modules = {
    darwin.macos = {
      homebrew.casks = [ "rex-app" ];

      # No dedicated nix-darwin option exists for this.
      system.defaults.CustomUserPreferences."com.superlogical.rex" = {
        "rex.developer-mode-enabled" = true;
        "Workspace.experiments.isAdvancedAppearanceEnabled" = true;
        "Workspace.experiments.usesNewQuickSwitcher" = true;
        "Workspace.prefersGeneratedTitles" = false;
        "Workspace.usesAdvancedCustomization" = true;
        "Workspace.windowTransparencyPercent" = 50;
      };
    };

    homeManager.macos = {
      xdg.configFile."rex/init.lua" = {
        source = ./init.lua;
        force = true;
      };

      programs.zsh.initContent = ''
        if [[ -n "$REX_BIN_DIR" ]]; then
          _rex_title() {
            printf '\e]2;%s\a' "''${(V)1}"
          }
          _rex_title_precmd() {
            _rex_title "''${(%):-%1~} zsh"
          }
          _rex_title_preexec() {
            local -a cmd=(''${(z)1})
            _rex_title "''${(%):-%1~} ''${cmd[1]:t}"
          }
          _rex_session_name() {
            (( ZSH_SUBSHELL )) && return
            local name
            name=$(git rev-parse --show-toplevel 2>/dev/null) && name=''${name:t} || name=''${(%):-%1~}
            rex --timeout 1s session rename "$name" &>/dev/null
          }
          autoload -Uz add-zsh-hook
          add-zsh-hook precmd _rex_title_precmd
          add-zsh-hook preexec _rex_title_preexec
          add-zsh-hook chpwd _rex_session_name
          _rex_session_name
        fi
      '';
    };
  };
}
