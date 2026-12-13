{
  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      programs = {
        gh = {
          enable = true;
          gitCredentialHelper.enable = false;
          settings = {
            git_protocol = "https";
            telemetry = "disabled";
            aliases.co = "pr checkout";
          };
          extensions = [
            pkgs.gh-poi
            pkgs.gh-stack
            pkgs.gh-actions-lock
            (pkgs.callPackage ../packages/gh-infra/package.nix { })
          ];
        };

        gh-dash = {
          enable = true;
          settings = {
            pager = {
              diff = "delta";
            };
          };
        };

        agent-skills = {
          sources.gh-stack = {
            path = pkgs.gh-stack.src;
            subdir = "skills";
          };
          skills.explicit.gh-stack = {
            from = "gh-stack";
            path = "gh-stack";
          };
        };
      };
    };
}
