{ llmAgents, ... }:

{
  home.packages = [ llmAgents.ccusage ];

  home.sessionVariables.CCUSAGE_TELEMETRY_DISABLED = "1";
}
