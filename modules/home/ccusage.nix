{ inputs, ... }:
{
  flake.modules.homeManager.base =
    { pkgs, ... }:

    {
      home.packages = [ inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.ccusage ];

      home.sessionVariables.CCUSAGE_TELEMETRY_DISABLED = "1";
    };
}
