{
  xdg.configFile."rex/init.lua" = {
    source = ./init.lua;
    force = true;
  };

  programs.zsh.initContent = ''
    if [[ -n "$REX_BIN_DIR" ]]; then
      export CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1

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
      autoload -Uz add-zsh-hook
      add-zsh-hook precmd _rex_title_precmd
      add-zsh-hook preexec _rex_title_preexec
    fi
  '';
}
