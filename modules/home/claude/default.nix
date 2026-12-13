{
  flake.modules.homeManager.base =
    { config, ... }:

    {
      home.file = {
        ".claude/CLAUDE.md".source =
          config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/modules/home/codex/AGENTS.md";
        ".claude/settings.json".source =
          config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/modules/home/claude/settings.json";
        ".claude/statusline.ts".source =
          config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/modules/home/claude/statusline.ts";
        ".claude/skills/commit".source =
          config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/modules/home/skills/commit";
        ".claude/skills/create-pr".source =
          config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/modules/home/skills/create-pr";
        ".claude/skills/create-issue".source =
          config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/modules/home/skills/create-issue";
      };
    };
}
