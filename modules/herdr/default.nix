{ inputs, ... }:
{
  flake.modules.homeManager.base =
    {
      config,
      pkgs,
      ...
    }:

    {
      home.packages = [ inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.herdr ];

      # herdr rewrites config.toml itself, so link the repo copy out of store.
      xdg.configFile."herdr/config.toml" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.host.dotfilesPath}/modules/herdr/config.toml";
        force = true;
      };
    };
}
