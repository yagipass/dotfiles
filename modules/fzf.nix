{
  flake.modules.homeManager.base = {
    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
      historyWidget.command = ""; # leave Ctrl-R to atuin
    };
  };
}
