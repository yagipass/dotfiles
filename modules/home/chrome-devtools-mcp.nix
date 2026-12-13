{
  flake.modules.homeManager.darwin =
    { lib, pkgs, ... }:

    let
      inherit (import ../../packages/node { inherit pkgs; }) chrome-devtools-mcp;
      env = {
        CHROME_DEVTOOLS_MCP_NO_UPDATE_CHECKS = "1";
        CHROME_DEVTOOLS_MCP_NO_USAGE_STATISTICS = "1";
      };
    in
    {
      home = {
        packages = [ chrome-devtools-mcp ];

        sessionVariables = env;

        file.".claude/skills/chrome-devtools-mcp/.claude-plugin/plugin.json".text = builtins.toJSON {
          name = "chrome-devtools-mcp";
          inherit (chrome-devtools-mcp) version;
          description = "Chrome DevTools MCP server";
          mcpServers.chrome-devtools = {
            command = lib.getExe chrome-devtools-mcp;
            inherit env;
          };
        };
      };

      xdg.configFile."cd4a/config.json".text = builtins.toJSON {
        usageStatistics = false;
        performanceCrux = false;
        channel = "beta";
      };
    };
}
