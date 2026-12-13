{
  flake.modules.homeManager.base =
    { config, ... }:

    {
      home.file = {
        ".claude/CLAUDE.md".source =
          config.lib.file.mkOutOfStoreSymlink "${config.host.dotfilesPath}/modules/codex/AGENTS.md";
        ".claude/settings.json".source =
          config.lib.file.mkOutOfStoreSymlink "${config.host.dotfilesPath}/modules/claude/settings.json";
        ".claude/statusline.ts".source =
          config.lib.file.mkOutOfStoreSymlink "${config.host.dotfilesPath}/modules/claude/statusline.ts";
      };
    };
}
