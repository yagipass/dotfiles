{ inputs, ... }:
{
  flake.modules.homeManager.macos =
    { lib, pkgs, ... }:

    let
      inherit (import ../packages/node { inherit pkgs; }) chrome-devtools-mcp;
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

      programs.agent-skills = {
        sources.chrome-devtools-mcp = {
          path = inputs.chrome-devtools-mcp-skills;
          subdir = "skills";
        };
        skills.explicit = {
          chrome-devtools-cli = {
            from = "chrome-devtools-mcp";
            path = "chrome-devtools-cli";
          };
          inspect-in-devtools = {
            from = "chrome-devtools-mcp";
            path = "inspect-in-devtools";
            agents = [ "claude" ];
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
