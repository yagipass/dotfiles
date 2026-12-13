{
  flake.modules.homeManager = {
    base =
      { config, ... }:
      {
        home.file.".codex/AGENTS.md".source =
          config.lib.file.mkOutOfStoreSymlink "${config.host.dotfilesPath}/modules/codex/AGENTS.md";
      };

    macos =
      { config, ... }:
      {
        home.file.".codex/keybindings.json".source =
          config.lib.file.mkOutOfStoreSymlink "${config.host.dotfilesPath}/modules/codex/keybindings.json";
      };
  };
}
