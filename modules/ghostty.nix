let
  settings = {
    background-opacity = "0.8";
    background-blur-radius = 20;
    copy-on-select = true;
    clipboard-read = "deny";
    clipboard-write = "allow";
  };
in
{
  flake.modules = {
    darwin.macos = {
      homebrew.casks = [ "ghostty" ];
    };

    homeManager.macos = {
      programs.ghostty = {
        enable = true;
        package = null; # installed as a Homebrew cask

        settings = settings // {
          macos-titlebar-style = "transparent";
          macos-window-shadow = true;

          keybind = [
            # \x02 is the herdr prefix key (C-b).
            "cmd+enter=text:\\x02-"
            "cmd+shift+enter=text:\\x02v"
            "cmd+left=text:\\x02h"
            "cmd+down=text:\\x02j"
            "cmd+up=text:\\x02k"
            "cmd+right=text:\\x02l"
            "cmd+shift+left=text:\\x02\\x1bh"
            "cmd+shift+down=text:\\x02\\x1bj"
            "cmd+shift+up=text:\\x02\\x1bk"
            "cmd+shift+right=text:\\x02\\x1bl"
            "cmd+w=text:\\x02w"
            "cmd+g=text:\\x02g/"
            "cmd+digit_1=text:\\x02\\x1b1"
            "cmd+digit_2=text:\\x02\\x1b2"
            "cmd+digit_3=text:\\x02\\x1b3"
            "cmd+digit_4=text:\\x02\\x1b4"
            "cmd+digit_5=text:\\x02\\x1b5"
            "cmd+digit_6=text:\\x02\\x1b6"
            "cmd+digit_7=text:\\x02\\x1b7"
            "cmd+digit_8=text:\\x02\\x1b8"
            "cmd+digit_9=text:\\x02\\x1b9"
          ];
        };
      };
    };

    homeManager.desktop =
      { config, lib, ... }:
      let
        theme = lib.escapeShellArg "${config.xdg.configHome}/ghostty/themes/noctalia";
      in
      {
        programs.ghostty = {
          enable = true;
          settings = settings // {
            theme = "noctalia";
            keybind = [
              "super+c=copy_to_clipboard"
              "super+v=paste_from_clipboard"
            ];
          };
        };

        home.activation.ghosttyNoctaliaTheme =
          lib.hm.dag.entryBetween [ "onFilesChange" ] [ "linkGeneration" ]
            ''
              [[ -e ${theme} ]] || run install -Dm644 /dev/null ${theme}
            '';
      };
  };
}
