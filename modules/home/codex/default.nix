{
  config,
  lib,
  dotfilesPath,
  isDarwin,
  ...
}:

{
  home.file = {
    ".codex/AGENTS.md".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/modules/home/codex/AGENTS.md";
    ".codex/skills/commit".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/modules/home/skills/commit";
    ".codex/skills/create-pr".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/modules/home/skills/create-pr";
    ".codex/skills/create-issue".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/modules/home/skills/create-issue";
  }
  // lib.optionalAttrs isDarwin {
    ".codex/keybindings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/modules/home/codex/keybindings.json";
  };
}
