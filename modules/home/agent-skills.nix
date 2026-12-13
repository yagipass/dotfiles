{ inputs, ... }:
{
  flake.modules.homeManager.base =
    {
      lib,
      pkgs,
      ...
    }:

    {
      imports = [ inputs.agent-skills.homeManagerModules.default ];

      programs.agent-skills = {
        enable = true;

        sources = {
          mattpocock = {
            path = inputs.mattpocock-skills;
            subdir = "skills";
          };
          chrome-devtools-mcp = {
            path = inputs.chrome-devtools-mcp-skills;
            subdir = "skills";
          };
          verbatime = {
            path = inputs.verbatime;
            subdir = "skills";
          };
          gh-stack = {
            path = pkgs.gh-stack.src;
            subdir = "skills";
          };
        };

        skills.explicit = {
          grilling = {
            from = "mattpocock";
            path = "productivity/grilling";
          };
          vbtm = {
            from = "verbatime";
            path = "vbtm";
          };
          gh-stack = {
            from = "gh-stack";
            path = "gh-stack";
          };
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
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

        targets = {
          claude = {
            enable = true;
            structure = "link";
            dest = ".claude/skills";
          };
          codex = {
            enable = true;
            structure = "link";
            dest = ".codex/skills";
          };
        };
      };
    };
}
