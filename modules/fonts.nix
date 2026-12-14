{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      fonts = {
        packages = [
          pkgs.noto-fonts
          pkgs.noto-fonts-cjk-sans
          pkgs.noto-fonts-cjk-serif
        ];
        fontconfig.defaultFonts = {
          sansSerif = [
            "Noto Sans"
            "Noto Sans CJK JP"
          ];
          serif = [
            "Noto Serif"
            "Noto Serif CJK JP"
          ];
          monospace = [
            "Noto Sans Mono"
            "Noto Sans Mono CJK JP"
          ];
        };
      };
    };
}
