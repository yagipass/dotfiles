{ inputs, ... }:
{
  flake.modules.homeManager.base =
    { config, lib, ... }:
    {
      imports = [ inputs.agent-skills.homeManagerModules.default ];

      programs.agent-skills = {
        enable = true;

        sources.mattpocock = {
          path = inputs.mattpocock-skills;
          subdir = "skills";
        };

        skills.explicit.grilling = {
          from = "mattpocock";
          path = "productivity/grilling";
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

      home.file = lib.listToAttrs (
        lib.mapCartesianProduct
          (
            { agent, skill }:
            lib.nameValuePair "${agent}/skills/${skill}" {
              source = config.lib.file.mkOutOfStoreSymlink "${config.host.dotfilesPath}/modules/skills/${skill}";
            }
          )
          {
            agent = [
              ".claude"
              ".codex"
            ];
            skill = [
              "commit"
              "create-issue"
              "create-pr"
            ];
          }
      );
    };
}
