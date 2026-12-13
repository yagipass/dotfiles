{ inputs, ... }:
{
  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = [ inputs.verbatime.packages.${pkgs.stdenv.hostPlatform.system}.vbtm ];

      programs.agent-skills = {
        sources.verbatime = {
          path = inputs.verbatime;
          subdir = "skills";
        };
        skills.explicit.vbtm = {
          from = "verbatime";
          path = "vbtm";
        };
      };
    };
}
